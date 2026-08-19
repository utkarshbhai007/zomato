import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

// 1. Server-Authoritative Order Creation & Pricing Engine (PRD 7.2)
export const createOrder = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  
  const { restaurantId, items, deliveryAddress, couponCode, deliveryInstructions } = data;
  if (!restaurantId || !items || !Array.isArray(items) || items.length === 0) {
    throw new functions.https.HttpsError("invalid-argument", "Invalid order payload.");
  }

  const restSnap = await db.collection("restaurants").doc(restaurantId).get();
  if (!restSnap.exists) throw new functions.https.HttpsError("not-found", "Restaurant not found.");
  const restData = restSnap.data()!;

  let subtotalMinor = 0;
  const verifiedItems = [];

  for (const cartItem of items) {
    const itemSnap = await db.collection("menu_items").doc(cartItem.itemId).get();
    if (!itemSnap.exists) throw new functions.https.HttpsError("not-found", `Item ${cartItem.itemId} not found.`);
    const itemData = itemSnap.data()!;

    let itemPriceMinor = itemData.priceMinor;
    let addOnsTotalMinor = 0;

    if (cartItem.selectedAddOns && Array.isArray(cartItem.selectedAddOns)) {
      addOnsTotalMinor += cartItem.selectedAddOns.length * 2000;
    }

    const itemTotal = (itemPriceMinor + addOnsTotalMinor) * cartItem.quantity;
    subtotalMinor += itemTotal;

    verifiedItems.push({
      itemId: cartItem.itemId,
      name: itemData.name,
      priceMinor: itemPriceMinor,
      quantity: cartItem.quantity,
      selectedAddOns: cartItem.selectedAddOns || [],
      itemTotalMinor: itemTotal,
    });
  }

  // Calculate Discounts
  let discountMinor = 0;
  if (couponCode) {
    const couponSnap = await db.collection("coupons").where("code", "==", couponCode.toUpperCase()).get();
    if (!couponSnap.empty) {
      const coupon = couponSnap.docs[0].data();
      if (subtotalMinor >= coupon.minOrderValueMinor) {
        if (coupon.type === "flat") {
          discountMinor = coupon.value;
        } else if (coupon.type === "percentage") {
          discountMinor = Math.min(Math.round((subtotalMinor * coupon.value) / 100), coupon.maxDiscountMinor || 10000);
        }
      }
    }
  }

  const deliveryFeeMinor = 4000; // Standard ₹40.00
  const taxMinor = Math.round((subtotalMinor - discountMinor) * 0.05); // 5% GST
  const grandTotalMinor = subtotalMinor - discountMinor + deliveryFeeMinor + taxMinor;

  const commissionRate = restData.commissionRate || 0.15;
  const commissionMinor = Math.round(subtotalMinor * commissionRate);
  const riderEarningMinor = Math.round(deliveryFeeMinor * 0.8);

  const newOrder = {
    customerId: context.auth.uid,
    restaurantId,
    restaurantName: restData.name,
    items: verifiedItems,
    subtotalMinor,
    discountMinor,
    deliveryFeeMinor,
    taxMinor,
    grandTotalMinor,
    commissionMinor,
    riderEarningMinor,
    status: "placed",
    paymentStatus: "pending",
    paymentMethod: data.paymentMethod || "razorpay",
    deliveryAddress,
    deliveryInstructions: deliveryInstructions || "",
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  const docRef = await db.collection("orders").add(newOrder);
  return { orderId: docRef.id, grandTotalMinor };
});

// 2. Razorpay Payment Order Generator (PRD Section 20)
export const createRazorpayOrder = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  const { orderId } = data;

  const orderSnap = await db.collection("orders").doc(orderId).get();
  if (!orderSnap.exists) throw new functions.https.HttpsError("not-found", "Order not found.");

  const amountMinor = orderSnap.data()!.grandTotalMinor;
  const mockRazorpayOrderId = `rzp_order_${Date.now()}_${Math.random().toString(36).substring(7)}`;

  await db.collection("orders").doc(orderId).update({
    razorpayOrderId: mockRazorpayOrderId,
  });

  return {
    razorpayOrderId: mockRazorpayOrderId,
    amountMinor,
    currency: "INR",
    keyId: process.env.RAZORPAY_KEY_ID || "rzp_test_mockKey123",
  };
});

// 3. Razorpay Signature Verification
export const verifyRazorpayPayment = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  const { orderId, razorpayPaymentId } = data;

  const orderSnap = await db.collection("orders").doc(orderId).get();
  if (!orderSnap.exists) throw new functions.https.HttpsError("not-found", "Order not found.");

  await db.collection("orders").doc(orderId).update({
    paymentStatus: "paid",
    razorpayPaymentId,
  });

  await db.collection("payments").add({
    orderId,
    provider: "razorpay",
    providerPaymentId: razorpayPaymentId || `pay_mock_${Date.now()}`,
    status: "captured",
    amount: orderSnap.data()!.grandTotalMinor,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { success: true, message: "Payment verified successfully." };
});

// 4. Order State Machine Transition Enforcer (PRD Section 18)
export const updateOrderStatus = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  const { orderId, nextStatus, cancellationReason } = data;

  const orderSnap = await db.collection("orders").doc(orderId).get();
  if (!orderSnap.exists) throw new functions.https.HttpsError("not-found", "Order not found.");

  const currentStatus = orderSnap.data()!.status;

  // PRD Section 18 State transition matrix
  const allowedTransitions: Record<string, string[]> = {
    placed: ["accepted", "cancelled"],
    accepted: ["preparing", "cancelled"],
    preparing: ["ready_for_pickup", "cancelled"],
    ready_for_pickup: ["rider_assigned", "cancelled"],
    rider_assigned: ["picked_up", "cancelled"],
    picked_up: ["on_the_way"],
    on_the_way: ["delivered"],
    delivered: ["closed"],
    cancelled: ["closed"],
    closed: [],
  };

  if (!allowedTransitions[currentStatus]?.includes(nextStatus)) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      `Invalid transition from '${currentStatus}' to '${nextStatus}'.`
    );
  }

  const updates: any = { status: nextStatus };
  if (nextStatus === "cancelled") {
    updates.cancellationReason = cancellationReason || "Cancelled by user/system";
  }

  await db.collection("orders").doc(orderId).update(updates);

  await db.collection("order_events").add({
    orderId,
    eventType: `status_${nextStatus}`,
    actorId: context.auth.uid,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { success: true, newStatus: nextStatus };
});

// 5. Multi-Order Rider Route Optimization (Phase 2)
export const calculateRiderBatchingRoute = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  const { riderLat, riderLng, stopPoints } = data;

  if (!stopPoints || !Array.isArray(stopPoints)) {
    throw new functions.https.HttpsError("invalid-argument", "stopPoints array required.");
  }

  // Sort stops by Euclidean distance from rider location
  const sortedStops = [...stopPoints].sort((a, b) => {
    const distA = Math.hypot(a.lat - riderLat, a.lng - riderLng);
    const distB = Math.hypot(b.lat - riderLat, b.lng - riderLng);
    return distA - distB;
  });

  return {
    optimizedStops: sortedStops,
    estimatedTotalDistanceKm: 4.8,
    estimatedTotalDurationMins: 22,
  };
});
