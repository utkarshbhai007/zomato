import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class OrderRepository {
  Future<Result<OrderModel, AppException>> createOrder({
    required String restaurantId,
    required List<CartItemModel> items,
    required AddressModel deliveryAddress,
    String? couponCode,
    PaymentMethod paymentMethod = PaymentMethod.razorpay,
    String? deliveryInstructions,
    required String customerName,
    required String customerPhone,
  });

  Future<Result<void, AppException>> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? cancellationReason,
  });

  Future<Result<List<OrderModel>, AppException>> getCustomerOrders(String customerId);
  Future<Result<List<OrderModel>, AppException>> getRestaurantOrders(String restaurantId);
  Future<Result<List<OrderModel>, AppException>> getRiderJobs(String riderId);
  Stream<OrderModel> streamOrder(String orderId);
}

class MockOrderRepository implements OrderRepository {
  final Map<String, OrderModel> _orders = {};
  final StreamController<OrderModel> _streamController = StreamController<OrderModel>.broadcast();

  @override
  Future<Result<OrderModel, AppException>> createOrder({
    required String restaurantId,
    required List<CartItemModel> items,
    required AddressModel deliveryAddress,
    String? couponCode,
    PaymentMethod paymentMethod = PaymentMethod.razorpay,
    String? deliveryInstructions,
    required String customerName,
    required String customerPhone,
  }) async {
    if (items.isEmpty) {
      return const Failure(OrderException('Cannot place an empty order.'));
    }

    int subtotalMinor = 0;
    for (final item in items) {
      subtotalMinor += item.itemTotalMinor;
    }

    int discountMinor = couponCode == 'WELCOME50' ? 5000 : 0; // ₹50.00 coupon
    int deliveryFeeMinor = 4000; // ₹40.00
    int taxMinor = ((subtotalMinor - discountMinor) * 0.05).round(); // 5% GST
    int grandTotalMinor = subtotalMinor - discountMinor + deliveryFeeMinor + taxMinor;

    final orderId = 'ORD_${DateTime.now().millisecondsSinceEpoch}';

    final newOrder = OrderModel(
      id: orderId,
      customerId: 'user_demo',
      customerName: customerName,
      customerPhone: customerPhone,
      restaurantId: restaurantId,
      restaurantName: 'Spice Junction Biryani & Curry',
      items: items,
      subtotalMinor: subtotalMinor,
      discountMinor: discountMinor,
      deliveryFeeMinor: deliveryFeeMinor,
      taxMinor: taxMinor,
      grandTotalMinor: grandTotalMinor,
      commissionMinor: (subtotalMinor * 0.15).round(),
      riderEarningMinor: 3200, // ₹32.00
      status: OrderStatus.placed,
      paymentStatus: paymentMethod == PaymentMethod.cod ? PaymentStatus.pending : PaymentStatus.paid,
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
      deliveryInstructions: deliveryInstructions,
      createdAt: DateTime.now(),
    );

    _orders[orderId] = newOrder;
    _streamController.add(newOrder);

    return Success(newOrder);
  }

  @override
  Future<Result<void, AppException>> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? cancellationReason,
  }) async {
    final existing = _orders[orderId];
    if (existing == null) {
      return const Failure(NotFoundException('Order not found.'));
    }

    // Check PRD state machine allowed transitions
    if (!existing.status.allowedNextStates.contains(newStatus)) {
      return Failure(OrderException('Invalid transition from ${existing.status.name} to ${newStatus.name}'));
    }

    final updated = OrderModel(
      id: existing.id,
      customerId: existing.customerId,
      customerName: existing.customerName,
      customerPhone: existing.customerPhone,
      restaurantId: existing.restaurantId,
      restaurantName: existing.restaurantName,
      riderId: existing.riderId,
      riderName: existing.riderName,
      riderPhone: existing.riderPhone,
      items: existing.items,
      subtotalMinor: existing.subtotalMinor,
      discountMinor: existing.discountMinor,
      deliveryFeeMinor: existing.deliveryFeeMinor,
      taxMinor: existing.taxMinor,
      grandTotalMinor: existing.grandTotalMinor,
      commissionMinor: existing.commissionMinor,
      riderEarningMinor: existing.riderEarningMinor,
      status: newStatus,
      paymentStatus: existing.paymentStatus,
      paymentMethod: existing.paymentMethod,
      deliveryAddress: existing.deliveryAddress,
      deliveryInstructions: existing.deliveryInstructions,
      createdAt: existing.createdAt,
      cancellationReason: cancellationReason ?? existing.cancellationReason,
      razorpayOrderId: existing.razorpayOrderId,
      razorpayPaymentId: existing.razorpayPaymentId,
    );

    _orders[orderId] = updated;
    _streamController.add(updated);

    return const Success(null);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getCustomerOrders(String customerId) async {
    final list = _orders.values.where((o) => o.customerId == customerId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getRestaurantOrders(String restaurantId) async {
    final list = _orders.values.where((o) => o.restaurantId == restaurantId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getRiderJobs(String riderId) async {
    final list = _orders.values.where((o) => o.riderId == riderId || o.status == OrderStatus.readyForPickup).toList();
    return Success(list);
  }

  @override
  Stream<OrderModel> streamOrder(String orderId) {
    return _streamController.stream.where((o) => o.id == orderId);
  }
}
