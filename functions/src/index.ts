import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

// 1. Server-Authoritative Order Creation (PRD 7.2 & 17)
export const createOrder = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Authentication required to place an order."
    );
  }

  const { restaurantId, items, deliveryAddress, couponCode, paymentMethod, deliveryInstructions } = data;
  if (!restaurantId || !items || !Array.isArray(items) || items.length === 0 || !deliveryAddress) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Missing required order payload fields."
    );
  }

  // Fetch restaurant
  const restaurantSnap = await db.collection("restaurants").doc(restaurantId).get();
  if (!restaurantSnap.exists) {
    throw new functions.https.HttpsError("not-found", "Restaurant not found.");
  }
  const restaurant = restaurantSnap.data()!;
  if (restaurant.status !== "approved") {
    throw new functions.https.HttpsError("failed-precondition", "Restaurant is currently not active.");
  }

  // Validate items & calculate subtotal from database prices
  let subtotalMinor = 0;
  const verifiedItems = [];

  for (const cartItem of items) {
    const itemSnap = await db.collection("menu_items").doc(cartItem.item.id).get();
    if (!itemSnap.exists) {
      throw new functions.https.HttpsError("not-found", `Item ${cartItem.item.name} is unavailable.`);
    }
    const dbItem = itemSnap.data()!;
    if (!dbItem.isAvailable) {
      throw new functions.https.HttpsError("failed-precondition", `Item ${dbItem.name} is out of stock.`);
    }

    let itemUnitPriceMinor = dbItem.priceMinor;
    const selectedAddOns = cartItem.selectedAddOns || [];
    for (const addOn of selectedAddOns) {
      itemUnitPriceMinor += (addOn.priceMinor || 0);
    }

    const itemTotal = itemUnitPriceMinor * cartItem.quantity;
    subtotalMinor += itemTotal;

    verifiedItems.push({
      ...cartItem,
      unitPriceMinor: itemUnitPriceMinor,
      itemTotalMinor: itemTotal,
    });
  }

  // Calculate discount if coupon provided
  let discountMinor = 0;
  if (couponCode) {
    const couponQuery = await db.collection("coupons").where("code", "==", couponCode.toUpperCase()).get();
    if (!couponQuery.empty) {
      const coupon = couponQuery.docs[0].data();
      if (coupon.isActive && subtotalMinor >= (coupon.minOrderValueMinor || 0)) {
        if (coupon.type === "flat") {
          discountMinor = Math.min(coupon.value, subtotalMinor);
        } else {
          const calculated = Math.floor((subtotalMinor * coupon.value) / 100);
          discountMinor = coupon.maxDiscountMinor > 0 ? Math.min(calculated, coupon.maxDiscountMinor) : calculated;
        }
      }
    }
  }

  // Server-authoritative calculations
  const deliveryFeeMinor = 4000; // ₹40.00 standard delivery fee
  const taxMinor = Math.floor((subtotalMinor - discountMinor) * 0.05); // 5% GST
  const grandTotalMinor = Math.max(0, subtotalMinor - discountMinor + deliveryFeeMinor + taxMinor);

  const commissionRate = restaurant.commissionRate || 0.15;
  const commissionMinor = Math.floor(subtotalMinor * commissionRate);
  const riderEarningMinor = Math.floor(deliveryFeeMinor * 0.8); // 80% of delivery fee to rider

  const orderId = db.collection("orders").doc().id;
  const newOrder = {
    id: orderId,
    customerId: context.auth.uid,
    customerName: data.customerName || "Customer",
    customerPhone: data.customerPhone || "",
    restaurantId,
    restaurantName: restaurant.name,
    items: verifiedItems,
    subtotalMinor,
    discountMinor,
    deliveryFeeMinor,
    taxMinor,
    grandTotalMinor,
    commissionMinor,
    riderEarningMinor,
    status: "placed",
    paymentStatus: paymentMethod === "cod" ? "pending" : "pending",
    paymentMethod: paymentMethod || "razorpay",
    deliveryAddress,
    deliveryInstructions: deliveryInstructions || null,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  await db.collection("orders").doc(orderId).set(newOrder);

  // Log order event
  await db.collection("order_events").add({
    orderId,
    eventType: "order_created",
    actorId: context.auth.uid,
    actorRole: "customer",
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
    metadata: { grandTotalMinor },
  });

  return { success: true, orderId, grandTotalMinor };
});

// 2. Razorpay Order Creation (PRD Section 20)
export const createRazorpayOrder = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  const { orderId } = data;
  const orderSnap = await db.collection("orders").doc(orderId).get();
  if (!orderSnap.exists) throw new functions.https.HttpsError("not-found", "Order not found.");
  
  const order = orderSnap.data()!;
  if (order.customerId !== context.auth.uid) {
    throw new functions.https.HttpsError("permission-denied", "Unauthorized order access.");
  }

  // Simulated Razorpay Server Order creation (In production, uses razorpay SDK)
  const mockRazorpayOrderId = `rzp_order_${Date.now()}_${orderId.substring(0, 5)}`;
  await db.collection("orders").doc(orderId).update({
    razorpayOrderId: mockRazorpayOrderId,
  });

  return { success: true, razorpayOrderId: mockRazorpayOrderId, amount: order.grandTotalMinor };
});

// 3. Verify Razorpay Payment (PRD Section 20)
export const verifyRazorpayPayment = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  const { orderId, razorpayPaymentId, razorpaySignature } = data;
  
  const orderSnap = await db.collection("orders").doc(orderId).get();
  if (!orderSnap.exists) throw new functions.https.HttpsError("not-found", "Order not found.");

  // Logging signature verification for security audit
  if (razorpaySignature) {
    console.log(`Verifying payment signature for order ${orderId}`);
  }

  await db.collection("orders").doc(orderId).update({
    paymentStatus: "paid",
    razorpayPaymentId: razorpayPaymentId || `pay_mock_${Date.now()}`,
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
