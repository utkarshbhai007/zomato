import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';
import '../utils/web_storage.dart';

abstract class OrderRepository {
  Future<Result<OrderModel, AppException>> createOrder({
    required String restaurantId,
    required List<CartItemModel> items,
    required AddressModel deliveryAddress,
    String? couponCode,
    PaymentMethod paymentMethod = PaymentMethod.razorpay,
    String? deliveryInstructions,
    String? idempotencyKey,
    required String customerName,
    required String customerPhone,
  });

  Future<Result<void, AppException>> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? cancellationReason,
  });

  Future<Result<OrderModel, AppException>> getOrderById(String orderId);
  Future<Result<List<OrderModel>, AppException>> getCustomerOrders(String customerId);
  Future<Result<List<OrderModel>, AppException>> getRestaurantOrders(String restaurantId);
  Future<Result<List<OrderModel>, AppException>> getRiderJobs(String riderId);
  Stream<OrderModel> streamOrder(String orderId);
  Stream<List<OrderModel>> streamAllOrders();
}

class MockOrderRepository implements OrderRepository {
  static final MockOrderRepository _instance = MockOrderRepository._internal();
  factory MockOrderRepository() => _instance;

  final Map<String, OrderModel> _orders = {};
  final StreamController<OrderModel> _streamController = StreamController<OrderModel>.broadcast();
  final StreamController<List<OrderModel>> _allOrdersStreamController = StreamController<List<OrderModel>>.broadcast();

  MockOrderRepository._internal() {
    _initWebSync();
  }

  void _initWebSync() {
    // Restore orders saved in browser storage if available
    final stored = loadOrdersFromWebStorage();
    if (stored != null && stored.isNotEmpty) {
      for (final order in stored) {
        _orders[order.id] = order;
      }
    }

    // Listen to real-time storage events from other open Chrome tabs/ports
    listenToWebStorageEvents((updatedList) {
      for (final order in updatedList) {
        _orders[order.id] = order;
        _streamController.add(order);
      }
      _allOrdersStreamController.add(_orders.values.toList());
    });

    if (_orders.isEmpty) {
      _seedDefaultOrders();
    }
  }

  void _seedDefaultOrders() {
    final defaultOrder = OrderModel(
      id: 'ORD_9001',
      customerId: 'user_demo',
      customerName: 'Aakash Verma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction Biryani & Curry',
      riderId: 'rider_me',
      riderName: 'Amit Kumar',
      riderPhone: '+919876543212',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'item_1',
            restaurantId: 'rest_1',
            name: 'Hyderabadi Chicken Dum Biryani',
            description: 'Aromatic basmati rice cooked with tender spiced chicken',
            priceMinor: 32000,
            categoryId: 'cat_1',
            isVeg: false,
          ),
          quantity: 2,
        ),
        CartItemModel(
          item: MenuItemModel(
            id: 'item_3',
            restaurantId: 'rest_1',
            name: 'Gulab Jamun (2 Pcs)',
            description: 'Soft melt-in-mouth milk dumplings in rose syrup',
            priceMinor: 8000,
            categoryId: 'cat_3',
            isVeg: true,
          ),
          quantity: 1,
        ),
      ],
      subtotalMinor: 72000,
      discountMinor: 5000,
      deliveryFeeMinor: 3500,
      taxMinor: 3600,
      grandTotalMinor: 74100,
      commissionMinor: 10800,
      riderEarningMinor: 4800,
      status: OrderStatus.delivered,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(
        id: 'addr_1',
        userId: 'user_demo',
        label: 'Home',
        lat: 12.9716,
        lng: 77.5946,
        formattedAddress: 'Flat 402, Green Glen Layout, Bellandur, Bengaluru',
        isDefault: true,
      ),
      deliveryInstructions: 'Ring bell and leave at door',
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
    );
    _orders[defaultOrder.id] = defaultOrder;
  }

  void _broadcastAndSave() {
    final list = _orders.values.toList();
    saveOrdersToWebStorage(list);
    _allOrdersStreamController.add(list);
  }

  @override
  Future<Result<OrderModel, AppException>> createOrder({
    required String restaurantId,
    required List<CartItemModel> items,
    required AddressModel deliveryAddress,
    String? couponCode,
    PaymentMethod paymentMethod = PaymentMethod.razorpay,
    String? deliveryInstructions,
    String? idempotencyKey,
    required String customerName,
    required String customerPhone,
  }) async {
    if (items.isEmpty) {
      return const Failure(OrderException('Cannot place an empty order.'));
    }

    if (idempotencyKey != null && _orders.containsKey(idempotencyKey)) {
      return Success(_orders[idempotencyKey]!);
    }

    int subtotalMinor = 0;
    for (final item in items) {
      subtotalMinor += item.itemTotalMinor;
    }

    int discountMinor = couponCode == 'WELCOME50' ? 5000 : 0;
    int deliveryFeeMinor = 4000;
    int taxMinor = ((subtotalMinor - discountMinor) * 0.05).round();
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
      riderEarningMinor: 3200,
      status: OrderStatus.placed,
      paymentStatus: paymentMethod == PaymentMethod.cod ? PaymentStatus.pending : PaymentStatus.paid,
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
      deliveryInstructions: deliveryInstructions,
      createdAt: DateTime.now(),
    );

    _orders[orderId] = newOrder;
    _streamController.add(newOrder);
    _broadcastAndSave();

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
      riderId: existing.riderId ?? 'rider_1',
      riderName: existing.riderName ?? 'Amit Kumar',
      riderPhone: existing.riderPhone ?? '+919876543212',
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
      scheduledDeliveryTime: existing.scheduledDeliveryTime,
      createdAt: existing.createdAt,
      cancellationReason: cancellationReason ?? existing.cancellationReason,
    );

    _orders[orderId] = updated;
    _streamController.add(updated);
    _broadcastAndSave();

    return const Success(null);
  }

  @override
  Future<Result<OrderModel, AppException>> getOrderById(String orderId) async {
    final order = _orders[orderId];
    if (order != null) return Success(order);
    return const Failure(NotFoundException('Order not found.'));
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getCustomerOrders(String customerId) async {
    final list = _orders.values.where((o) => o.customerId == customerId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getRestaurantOrders(String restaurantId) async {
    final list = _orders.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getRiderJobs(String riderId) async {
    final list = _orders.values.where((o) => o.status == OrderStatus.readyForPickup || o.status == OrderStatus.pickedUp || o.status == OrderStatus.onTheWay).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Stream<OrderModel> streamOrder(String orderId) {
    return _streamController.stream.where((o) => o.id == orderId);
  }

  @override
  Stream<List<OrderModel>> streamAllOrders() {
    return _allOrdersStreamController.stream;
  }
}
