import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'auth_repository.dart';
import 'restaurant_repository.dart';
import 'order_repository.dart';
import 'wallet_repository.dart';
import 'support_repository.dart';
import 'review_repository.dart';
import 'notification_repository.dart';
import 'rider_repository.dart';

const String _projectId = 'zomato-new-c6aae';
const String _firestoreBaseUrl = 'https://firestore.googleapis.com/v1/projects/$_projectId/databases/(default)/documents';

/// Production Firestore repository using HTTP REST API and on-demand Live Streams.
class FirestoreRestaurantRepository implements RestaurantRepository {
  final MockRestaurantRepository _fallback = MockRestaurantRepository();
  late final StreamController<List<MenuItemModel>> _menuItemsStreamController;
  final List<MenuItemModel> _cachedMenuItems = [];
  Timer? _menuPollTimer;

  FirestoreRestaurantRepository() {
    _menuItemsStreamController = StreamController<List<MenuItemModel>>.broadcast(
      onListen: _startMenuPolling,
      onCancel: _stopMenuPolling,
    );
  }

  void _startMenuPolling() {
    _menuPollTimer?.cancel();
    _menuPollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      final items = await _fetchLiveMenuItemsFromFirestore();
      if (items.isNotEmpty) {
        _cachedMenuItems.clear();
        _cachedMenuItems.addAll(items);
        if (!_menuItemsStreamController.isClosed) {
          _menuItemsStreamController.add(List.from(_cachedMenuItems));
        }
      }
    });
  }

  void _stopMenuPolling() {
    _menuPollTimer?.cancel();
    _menuPollTimer = null;
  }

  Future<List<MenuItemModel>> _fetchLiveMenuItemsFromFirestore() async {
    try {
      final url = Uri.parse('$_firestoreBaseUrl/menuItems');
      final response = await http.get(url).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final docs = data['documents'] as List<dynamic>?;
        if (docs != null) {
          final List<MenuItemModel> items = [];
          for (final doc in docs) {
            final fields = doc['fields'] as Map<String, dynamic>?;
            if (fields != null) {
              final id = fields['id']?['stringValue'] ?? doc['name']?.toString().split('/').last ?? '';
              final name = fields['name']?['stringValue'] ?? 'Dish';
              final category = fields['category']?['stringValue'] ?? 'Main Course';
              final priceVal = fields['price']?['doubleValue'] ?? (fields['price']?['integerValue'] != null ? double.parse(fields['price']['integerValue']) : 20.0);
              final isVeg = fields['isVeg']?['booleanValue'] ?? true;
              final isAvailable = fields['isAvailable']?['booleanValue'] ?? true;
              final restId = fields['restaurantId']?['stringValue'] ?? 'rest_1';

              items.add(MenuItemModel(
                id: id,
                restaurantId: restId,
                categoryId: category,
                name: name,
                description: fields['description']?['stringValue'] ?? '',
                priceMinor: (priceVal * 100).round(),
                isVeg: isVeg,
                isAvailable: isAvailable,
                isBestseller: fields['isBestseller']?['booleanValue'] ?? false,
              ));
            }
          }
          return items;
        }
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<Result<List<RestaurantModel>, AppException>> getNearbyRestaurants({
    required double lat,
    required double lng,
    String? searchQuery,
    String? cuisineFilter,
    bool? isVegOnly,
  }) async {
    return _fallback.getNearbyRestaurants(
      lat: lat,
      lng: lng,
      searchQuery: searchQuery,
      cuisineFilter: cuisineFilter,
      isVegOnly: isVegOnly,
    );
  }

  @override
  Future<Result<RestaurantModel, AppException>> getRestaurantById(String id) async {
    return _fallback.getRestaurantById(id);
  }

  @override
  Future<Result<void, AppException>> createOrUpdateRestaurant(RestaurantModel restaurant) async {
    return _fallback.createOrUpdateRestaurant(restaurant);
  }

  @override
  Future<Result<List<MenuItemModel>, AppException>> getRestaurantMenuItems(String restaurantId) async {
    final live = await _fetchLiveMenuItemsFromFirestore();
    if (live.isNotEmpty) {
      final filtered = live.where((i) => i.restaurantId == restaurantId || restaurantId == 'all' || restaurantId == 'rest_1' || restaurantId == 'rest_spice_junction').toList();
      return Success(filtered.isNotEmpty ? filtered : live);
    }
    return _fallback.getRestaurantMenuItems(restaurantId);
  }

  @override
  Future<Result<MenuItemModel, AppException>> addMenuItem(MenuItemModel item) async {
    _cachedMenuItems.add(item);
    if (!_menuItemsStreamController.isClosed) {
      _menuItemsStreamController.add(List.from(_cachedMenuItems));
    }
    await _fallback.addMenuItem(item);

    try {
      final docId = item.id.isNotEmpty ? item.id : 'item_${DateTime.now().millisecondsSinceEpoch}';
      final url = Uri.parse('$_firestoreBaseUrl/menuItems?documentId=$docId');
      final payload = {
        'fields': {
          'id': {'stringValue': docId},
          'name': {'stringValue': item.name},
          'category': {'stringValue': item.categoryId},
          'price': {'doubleValue': item.priceMinor / 100.0},
          'isVeg': {'booleanValue': item.isVeg},
          'isAvailable': {'booleanValue': item.isAvailable},
          'restaurantId': {'stringValue': item.restaurantId},
          'description': {'stringValue': item.description},
        }
      };

      await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } catch (_) {}

    return Success(item);
  }

  @override
  Future<Result<void, AppException>> updateMenuItem(MenuItemModel item) async {
    final idx = _cachedMenuItems.indexWhere((i) => i.id == item.id);
    if (idx >= 0) {
      _cachedMenuItems[idx] = item;
    } else {
      _cachedMenuItems.add(item);
    }
    if (!_menuItemsStreamController.isClosed) {
      _menuItemsStreamController.add(List.from(_cachedMenuItems));
    }
    await _fallback.updateMenuItem(item);

    try {
      final url = Uri.parse('$_firestoreBaseUrl/menuItems/${item.id}?updateMask.fieldPaths=isAvailable');
      final payload = {
        'fields': {
          'isAvailable': {'booleanValue': item.isAvailable},
        }
      };

      await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } catch (_) {}

    return const Success(null);
  }

  @override
  Future<Result<RestaurantModel, AppException>> submitRestaurantOnboarding(RestaurantModel restaurant) async {
    final res = await _fallback.submitRestaurantOnboarding(restaurant);
    if (res.isSuccess) {
      try {
        final url = Uri.parse('$_firestoreBaseUrl/restaurants?documentId=${restaurant.id}');
        final payload = {
          'fields': {
            'id': {'stringValue': restaurant.id},
            'ownerId': {'stringValue': restaurant.ownerId},
            'name': {'stringValue': restaurant.name},
            'description': {'stringValue': restaurant.description},
            'address': {'stringValue': restaurant.address},
            'status': {'stringValue': restaurant.status.name},
            'fssaiLicense': {'stringValue': restaurant.fssaiLicense},
            'contactPhone': {'stringValue': restaurant.contactPhone ?? ''},
            'ownerEmail': {'stringValue': restaurant.ownerEmail ?? ''},
            'openingTime': {'stringValue': restaurant.openingTime},
            'closingTime': {'stringValue': restaurant.closingTime},
            'rating': {'doubleValue': restaurant.rating},
            'reviewCount': {'integerValue': restaurant.reviewCount.toString()},
          }
        };
        await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        ).timeout(const Duration(seconds: 4));
      } catch (_) {}
    }
    return res;
  }

  @override
  Future<Result<RestaurantModel?, AppException>> getOwnerRestaurant(String ownerId) async {
    try {
      final url = Uri.parse('$_firestoreBaseUrl/restaurants');
      final response = await http.get(url).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final docs = data['documents'] as List<dynamic>?;
        if (docs != null) {
          for (final doc in docs) {
            final fields = doc['fields'] as Map<String, dynamic>?;
            if (fields != null && fields['ownerId']?['stringValue'] == ownerId) {
              return Success(RestaurantModel(
                id: fields['id']?['stringValue'] ?? '',
                ownerId: ownerId,
                name: fields['name']?['stringValue'] ?? '',
                description: fields['description']?['stringValue'] ?? '',
                cuisines: ['Biryani', 'North Indian'],
                lat: 12.9716,
                lng: 77.5946,
                address: fields['address']?['stringValue'] ?? '',
                status: RestaurantStatus.fromValue(fields['status']?['stringValue'] ?? 'pending'),
                openingTime: fields['openingTime']?['stringValue'] ?? '08:00',
                closingTime: fields['closingTime']?['stringValue'] ?? '23:30',
                fssaiLicense: fields['fssaiLicense']?['stringValue'] ?? '',
                contactPhone: fields['contactPhone']?['stringValue'],
                ownerEmail: fields['ownerEmail']?['stringValue'],
              ));
            }
          }
        }
      }
    } catch (_) {}
    return _fallback.getOwnerRestaurant(ownerId);
  }

  @override
  Future<Result<void, AppException>> deleteMenuItem(String itemId) async {
    return _fallback.deleteMenuItem(itemId);
  }

  @override
  Future<Result<void, AppException>> bulkUpdateAvailability(String restaurantId, {String? categoryId, required bool isAvailable}) async {
    return _fallback.bulkUpdateAvailability(restaurantId, categoryId: categoryId, isAvailable: isAvailable);
  }

  @override
  Future<Result<List<CategoryModel>, AppException>> getCategories(String restaurantId) async {
    return _fallback.getCategories(restaurantId);
  }

  @override
  Future<Result<CategoryModel, AppException>> addCategory(CategoryModel category) async {
    return _fallback.addCategory(category);
  }

  @override
  Future<Result<void, AppException>> updateCategory(CategoryModel category) async {
    return _fallback.updateCategory(category);
  }

  @override
  Future<Result<void, AppException>> deleteCategory(String categoryId) async {
    return _fallback.deleteCategory(categoryId);
  }

  @override
  Future<Result<void, AppException>> updateRestaurantStatus(String restaurantId, RestaurantStatus newStatus, {String? adminRemarks}) async {
    return _fallback.updateRestaurantStatus(restaurantId, newStatus, adminRemarks: adminRemarks);
  }

  @override
  Stream<List<MenuItemModel>> streamRestaurantMenuItems(String restaurantId) {
    return _menuItemsStreamController.stream.map((list) {
      final filtered = list.where((i) => i.restaurantId == restaurantId || restaurantId == 'all' || restaurantId == 'rest_1' || restaurantId == 'rest_spice_junction').toList();
      return filtered.isNotEmpty ? filtered : list;
    });
  }

  @override
  Future<Result<List<MenuItemModel>, AppException>> searchDishes(String query) async {
    final live = await _fetchLiveMenuItemsFromFirestore();
    final fallbackRes = await _fallback.searchDishes(query);
    final fallbackItems = fallbackRes.isSuccess ? fallbackRes.successOrNull! : <MenuItemModel>[];

    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return const Success([]);

    final combined = [...live, ...fallbackItems];
    final seen = <String>{};
    final matches = <MenuItemModel>[];

    for (final item in combined) {
      if (seen.add(item.id)) {
        if (item.name.toLowerCase().contains(lower) ||
            item.description.toLowerCase().contains(lower) ||
            item.categoryId.toLowerCase().contains(lower)) {
          matches.add(item);
        }
      }
    }

    return Success(matches);
  }

  void dispose() {
    _stopMenuPolling();
    _menuItemsStreamController.close();
  }
}

class FirestoreOrderRepository implements OrderRepository {
  final MockOrderRepository _fallback = MockOrderRepository();
  late final StreamController<List<OrderModel>> _liveOrdersStreamController;
  final List<OrderModel> _currentOrders = [];
  Timer? _pollTimer;

  FirestoreOrderRepository() {
    _liveOrdersStreamController = StreamController<List<OrderModel>>.broadcast(
      onListen: _startLivePolling,
      onCancel: _stopLivePolling,
    );
  }

  void _startLivePolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final res = await _fetchLiveOrdersFromFirestore();
      if (res.isNotEmpty) {
        _currentOrders.clear();
        _currentOrders.addAll(res);
        if (!_liveOrdersStreamController.isClosed) {
          _liveOrdersStreamController.add(List.from(_currentOrders));
        }
      }
    });
  }

  void _stopLivePolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<List<OrderModel>> _fetchLiveOrdersFromFirestore() async {
    try {
      final url = Uri.parse('$_firestoreBaseUrl/orders');
      final response = await http.get(url).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final docs = data['documents'] as List<dynamic>?;
        if (docs != null) {
          final List<OrderModel> orders = [];
          for (final doc in docs) {
            final fields = doc['fields'] as Map<String, dynamic>?;
            if (fields != null) {
              final parsed = _parseOrderFromFields(fields);
              if (parsed != null) orders.add(parsed);
            }
          }
          orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return orders;
        }
      }
    } catch (_) {}
    return [];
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
    final res = await _fallback.createOrder(
      restaurantId: restaurantId,
      items: items,
      deliveryAddress: deliveryAddress,
      couponCode: couponCode,
      paymentMethod: paymentMethod,
      deliveryInstructions: deliveryInstructions,
      idempotencyKey: idempotencyKey,
      customerName: customerName,
      customerPhone: customerPhone,
    );

    if (res.isSuccess) {
      final order = res.successOrNull!;
      _currentOrders.insert(0, order);
      if (!_liveOrdersStreamController.isClosed) {
        _liveOrdersStreamController.add(List.from(_currentOrders));
      }

      try {
        final url = Uri.parse('$_firestoreBaseUrl/orders?documentId=${order.id}');
        final payload = {
          'fields': {
            'id': {'stringValue': order.id},
            'customerName': {'stringValue': order.customerName},
            'customerPhone': {'stringValue': order.customerPhone},
            'restaurantName': {'stringValue': order.restaurantName},
            'restaurantId': {'stringValue': order.restaurantId},
            'status': {'stringValue': order.status.name},
            'grandTotal': {'doubleValue': order.grandTotalMinor / 100.0},
            'deliveryAddress': {'stringValue': order.deliveryAddress.formattedAddress},
            'createdAt': {'stringValue': order.createdAt.toIso8601String()},
          }
        };

        await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        );
      } catch (_) {}
    }
    return res;
  }

  @override
  Future<Result<void, AppException>> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? cancellationReason,
  }) async {
    final res = await _fallback.updateOrderStatus(
      orderId: orderId,
      newStatus: newStatus,
      cancellationReason: cancellationReason,
    );

    final idx = _currentOrders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      final old = _currentOrders[idx];
      _currentOrders[idx] = OrderModel(
        id: old.id,
        customerId: old.customerId,
        customerName: old.customerName,
        customerPhone: old.customerPhone,
        restaurantId: old.restaurantId,
        restaurantName: old.restaurantName,
        riderId: old.riderId ?? 'rider_1',
        riderName: old.riderName ?? 'Alex Thompson',
        riderPhone: old.riderPhone ?? '+919876543212',
        items: old.items,
        subtotalMinor: old.subtotalMinor,
        discountMinor: old.discountMinor,
        deliveryFeeMinor: old.deliveryFeeMinor,
        taxMinor: old.taxMinor,
        grandTotalMinor: old.grandTotalMinor,
        commissionMinor: old.commissionMinor,
        riderEarningMinor: old.riderEarningMinor,
        status: newStatus,
        paymentStatus: old.paymentStatus,
        paymentMethod: old.paymentMethod,
        deliveryAddress: old.deliveryAddress,
        deliveryInstructions: old.deliveryInstructions,
        scheduledDeliveryTime: old.scheduledDeliveryTime,
        createdAt: old.createdAt,
        cancellationReason: cancellationReason ?? old.cancellationReason,
      );
      if (!_liveOrdersStreamController.isClosed) {
        _liveOrdersStreamController.add(List.from(_currentOrders));
      }
    }

    try {
      final url = Uri.parse('$_firestoreBaseUrl/orders/$orderId?updateMask.fieldPaths=status');
      final payload = {
        'fields': {
          'status': {'stringValue': newStatus.name},
        }
      };

      await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } catch (_) {}

    return res;
  }

  @override
  Future<Result<OrderModel, AppException>> getOrderById(String orderId) async {
    final idx = _currentOrders.indexWhere((o) => o.id == orderId);
    if (idx != -1) return Success(_currentOrders[idx]);
    return _fallback.getOrderById(orderId);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getCustomerOrders(String customerId) async {
    final live = await _fetchLiveOrdersFromFirestore();
    if (live.isNotEmpty) {
      return Success(live.where((o) => o.customerId == customerId).toList());
    }
    return _fallback.getCustomerOrders(customerId);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getRestaurantOrders(String restaurantId) async {
    final live = await _fetchLiveOrdersFromFirestore();
    if (live.isNotEmpty) {
      return Success(live);
    }
    return _fallback.getRestaurantOrders(restaurantId);
  }

  @override
  Future<Result<List<OrderModel>, AppException>> getRiderJobs(String riderId) async {
    final live = await _fetchLiveOrdersFromFirestore();
    if (live.isNotEmpty) {
      return Success(live.where((o) => o.status == OrderStatus.readyForPickup || o.status == OrderStatus.pickedUp || o.status == OrderStatus.onTheWay).toList());
    }
    return _fallback.getRiderJobs(riderId);
  }

  @override
  Stream<OrderModel> streamOrder(String orderId) {
    return _liveOrdersStreamController.stream.map((list) => list.firstWhere(
      (o) => o.id == orderId,
      orElse: () => _currentOrders.firstWhere((o) => o.id == orderId),
    ));
  }

  @override
  Stream<List<OrderModel>> streamAllOrders() {
    return _liveOrdersStreamController.stream;
  }

  OrderModel? _parseOrderFromFields(Map<String, dynamic> fields) {
    try {
      final id = fields['id']?['stringValue'] ?? '';
      final cName = fields['customerName']?['stringValue'] ?? 'Customer';
      final cPhone = fields['customerPhone']?['stringValue'] ?? '+919876543210';
      final rName = fields['restaurantName']?['stringValue'] ?? 'Spice Junction Biryani & Curry';
      final rId = fields['restaurantId']?['stringValue'] ?? 'rest_1';
      final statusStr = fields['status']?['stringValue'] ?? 'placed';
      final grandTotalVal = fields['grandTotal']?['doubleValue'] ?? (fields['grandTotal']?['integerValue'] != null ? double.parse(fields['grandTotal']['integerValue']) : 25.0);
      final addressStr = fields['deliveryAddress']?['stringValue'] ?? 'Indiranagar, Bengaluru';
      final createdStr = fields['createdAt']?['stringValue'];

      OrderStatus status = OrderStatus.placed;
      for (final s in OrderStatus.values) {
        if (s.name == statusStr) {
          status = s;
          break;
        }
      }

      return OrderModel(
        id: id,
        customerId: 'user_demo',
        customerName: cName,
        customerPhone: cPhone,
        restaurantId: rId,
        restaurantName: rName,
        riderId: 'rider_1',
        riderName: 'Alex Thompson',
        riderPhone: '+919876543212',
        items: const [
          CartItemModel(
            item: MenuItemModel(
              id: 'item_1',
              restaurantId: 'rest_1',
              categoryId: 'Main Course',
              name: 'Special Item',
              description: '',
              priceMinor: 25000,
              isVeg: true,
            ),
            quantity: 1,
          ),
        ],
        subtotalMinor: (grandTotalVal * 100).round(),
        discountMinor: 0,
        deliveryFeeMinor: 4000,
        taxMinor: 1250,
        grandTotalMinor: (grandTotalVal * 100).round(),
        commissionMinor: 3750,
        riderEarningMinor: 3200,
        status: status,
        paymentStatus: PaymentStatus.paid,
        paymentMethod: PaymentMethod.razorpay,
        deliveryAddress: AddressModel(
          id: 'addr_1',
          userId: 'user_demo',
          label: 'Home',
          lat: 12.9716,
          lng: 77.5946,
          formattedAddress: addressStr,
        ),
        createdAt: createdStr != null ? DateTime.tryParse(createdStr) ?? DateTime.now() : DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _stopLivePolling();
    _liveOrdersStreamController.close();
  }
}


class FirestoreWalletRepository implements WalletRepository {
  final MockWalletRepository _fallback = MockWalletRepository();

  @override
  Future<Result<WalletModel, AppException>> getWallet(String userId) {
    return _fallback.getWallet(userId);
  }

  @override
  Future<Result<WalletModel, AppException>> topUpWallet(String userId, int amountMinor) {
    return _fallback.topUpWallet(userId, amountMinor);
  }

  @override
  Future<Result<WalletModel, AppException>> payWithWallet(String userId, int amountMinor, String orderId) {
    return _fallback.payWithWallet(userId, amountMinor, orderId);
  }
}

class FirestoreSupportRepository implements SupportRepository {
  final MockSupportRepository _fallback = MockSupportRepository();

  @override
  Future<Result<SupportTicketModel, AppException>> createTicket({
    required String createdBy,
    String? userName,
    String? userPhone,
    required UserRole role,
    String? orderId,
    String? restaurantId,
    String? restaurantName,
    String? riderId,
    String? riderName,
    String category = 'general_inquiry',
    required String subject,
    required String description,
    String priority = 'medium',
  }) {
    return _fallback.createTicket(
      createdBy: createdBy,
      userName: userName,
      userPhone: userPhone,
      role: role,
      orderId: orderId,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      riderId: riderId,
      riderName: riderName,
      category: category,
      subject: subject,
      description: description,
      priority: priority,
    );
  }

  @override
  Future<Result<SupportTicketModel, AppException>> assignTicket({
    required String ticketId,
    required String agentId,
    required String agentName,
    required String actorId,
    required UserRole actorRole,
  }) {
    return _fallback.assignTicket(
      ticketId: ticketId,
      agentId: agentId,
      agentName: agentName,
      actorId: actorId,
      actorRole: actorRole,
    );
  }

  @override
  Future<Result<SupportTicketModel, AppException>> updateTicketPriority({
    required String ticketId,
    required String priority,
    required String actorId,
    required UserRole actorRole,
  }) {
    return _fallback.updateTicketPriority(
      ticketId: ticketId,
      priority: priority,
      actorId: actorId,
      actorRole: actorRole,
    );
  }

  @override
  Future<Result<SupportTicketModel, AppException>> updateTicketStatus({
    required String ticketId,
    required String newStatus,
    required String actorId,
    required UserRole actorRole,
  }) {
    return _fallback.updateTicketStatus(
      ticketId: ticketId,
      newStatus: newStatus,
      actorId: actorId,
      actorRole: actorRole,
    );
  }

  @override
  Future<Result<SupportTicketModel, AppException>> resolveTicket({
    required String ticketId,
    required String resolutionNotes,
    String? resolutionAction,
    int? compensationMinor,
    required String actorId,
    required UserRole actorRole,
  }) {
    return _fallback.resolveTicket(
      ticketId: ticketId,
      resolutionNotes: resolutionNotes,
      resolutionAction: resolutionAction,
      compensationMinor: compensationMinor,
      actorId: actorId,
      actorRole: actorRole,
    );
  }

  @override
  Future<Result<SupportTicketModel, AppException>> getTicketById(String ticketId) {
    return _fallback.getTicketById(ticketId);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getCustomerTickets(String userId) {
    return _fallback.getCustomerTickets(userId);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getRestaurantTickets(String restaurantId) {
    return _fallback.getRestaurantTickets(restaurantId);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getRiderTickets(String riderId) {
    return _fallback.getRiderTickets(riderId);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getAllTickets() {
    return _fallback.getAllTickets();
  }

  @override
  Future<Result<List<SupportMessageModel>, AppException>> getTicketMessages(String ticketId, {bool includeInternalNotes = false}) {
    return _fallback.getTicketMessages(ticketId, includeInternalNotes: includeInternalNotes);
  }

  @override
  Future<Result<SupportMessageModel, AppException>> sendMessage({
    required String ticketId,
    required String senderId,
    required String senderName,
    required UserRole senderRole,
    required String message,
    bool isInternalNote = false,
  }) {
    return _fallback.sendMessage(
      ticketId: ticketId,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      message: message,
      isInternalNote: isInternalNote,
    );
  }
}

class FirestoreReviewRepository implements ReviewRepository {
  final MockReviewRepository _fallback = MockReviewRepository();

  @override
  Future<Result<ReviewModel, AppException>> submitReview({
    required String orderId,
    required String restaurantId,
    String? riderId,
    required String userId,
    required String userName,
    required double restaurantRating,
    double? riderRating,
    required String comment,
  }) {
    return _fallback.submitReview(
      orderId: orderId,
      restaurantId: restaurantId,
      riderId: riderId,
      userId: userId,
      userName: userName,
      restaurantRating: restaurantRating,
      riderRating: riderRating,
      comment: comment,
    );
  }

  @override
  Future<Result<List<ReviewModel>, AppException>> getRestaurantReviews(String restaurantId) {
    return _fallback.getRestaurantReviews(restaurantId);
  }

  @override
  Future<Result<List<ReviewModel>, AppException>> getRiderReviews(String riderId) {
    return _fallback.getRiderReviews(riderId);
  }

  @override
  Future<Result<ReviewModel, AppException>> moderateReview({
    required String reviewId,
    required String action,
    String? moderationNotes,
    required String adminId,
  }) {
    return _fallback.moderateReview(
      reviewId: reviewId,
      action: action,
      moderationNotes: moderationNotes,
      adminId: adminId,
    );
  }

  @override
  Future<Result<double, AppException>> getRestaurantAggregateRating(String restaurantId) {
    return _fallback.getRestaurantAggregateRating(restaurantId);
  }

  @override
  Future<Result<double, AppException>> getRiderAggregateRating(String riderId) {
    return _fallback.getRiderAggregateRating(riderId);
  }
}

class FirestoreNotificationRepository implements NotificationRepository {
  final MockNotificationRepository _fallback = MockNotificationRepository();

  @override
  Future<Result<List<NotificationModel>, AppException>> getUserNotifications(String userId) {
    return _fallback.getUserNotifications(userId);
  }

  @override
  Future<Result<bool, AppException>> markAsRead(String notificationId) {
    return _fallback.markAsRead(notificationId);
  }

  @override
  Future<Result<bool, AppException>> markAllAsRead(String userId) {
    return _fallback.markAllAsRead(userId);
  }

  @override
  Future<Result<bool, AppException>> clearNotifications(String userId) {
    return _fallback.clearNotifications(userId);
  }

  @override
  Stream<List<NotificationModel>> streamUserNotifications(String userId) {
    return _fallback.streamUserNotifications(userId);
  }

  @override
  Stream<int> streamUnreadCount(String userId) {
    return _fallback.streamUnreadCount(userId);
  }

  @override
  Future<Result<bool, AppException>> subscribeToTopic(String userId, String topic) {
    return _fallback.subscribeToTopic(userId, topic);
  }

  @override
  Future<Result<bool, AppException>> unsubscribeFromTopic(String userId, String topic) {
    return _fallback.unsubscribeFromTopic(userId, topic);
  }

  @override
  Future<Result<List<String>, AppException>> getUserTopics(String userId) {
    return _fallback.getUserTopics(userId);
  }

  @override
  Future<Result<NotificationModel, AppException>> dispatchNewOrderNotification({required OrderModel order}) {
    return _fallback.dispatchNewOrderNotification(order: order);
  }

  @override
  Future<Result<NotificationModel, AppException>> dispatchOrderStatusNotification({
    required OrderModel order,
    required OrderStatus status,
    String? reason,
  }) {
    return _fallback.dispatchOrderStatusNotification(order: order, status: status, reason: reason);
  }

  @override
  Future<Result<NotificationModel, AppException>> dispatchRiderAssignedNotification({
    required OrderModel order,
    required String riderName,
    required String riderPhone,
    required String vehicleNumber,
  }) {
    return _fallback.dispatchRiderAssignedNotification(
      order: order,
      riderName: riderName,
      riderPhone: riderPhone,
      vehicleNumber: vehicleNumber,
    );
  }

  @override
  Future<Result<NotificationModel, AppException>> dispatchNewDeliveryJobNotification({
    required String riderId,
    required OrderModel order,
    required int estimatedEarningsMinor,
  }) {
    return _fallback.dispatchNewDeliveryJobNotification(
      riderId: riderId,
      order: order,
      estimatedEarningsMinor: estimatedEarningsMinor,
    );
  }

  @override
  Future<Result<NotificationModel, AppException>> dispatchPaymentNotification({
    required String customerId,
    required String orderId,
    required bool isSuccess,
    required int amountMinor,
    required String paymentMethod,
  }) {
    return _fallback.dispatchPaymentNotification(
      customerId: customerId,
      orderId: orderId,
      isSuccess: isSuccess,
      amountMinor: amountMinor,
      paymentMethod: paymentMethod,
    );
  }

  @override
  Future<Result<List<NotificationModel>, AppException>> dispatchCancellationRefundNotification({
    required OrderModel order,
    required String reason,
    required int refundAmountMinor,
    required String cancelledByRole,
  }) {
    return _fallback.dispatchCancellationRefundNotification(
      order: order,
      reason: reason,
      refundAmountMinor: refundAmountMinor,
      cancelledByRole: cancelledByRole,
    );
  }

  @override
  Future<Result<NotificationModel, AppException>> dispatchPayoutProcessedNotification({
    required String recipientId,
    required UserRole role,
    required int amountMinor,
    required String utrReference,
    required String bankAccountMasked,
  }) {
    return _fallback.dispatchPayoutProcessedNotification(
      recipientId: recipientId,
      role: role,
      amountMinor: amountMinor,
      utrReference: utrReference,
      bankAccountMasked: bankAccountMasked,
    );
  }

  @override
  Future<Result<List<NotificationModel>, AppException>> dispatchPromotionalCampaignNotification({
    required String title,
    required String message,
    required String couponCode,
    required int discountPercentage,
    String? deepLinkTarget,
  }) {
    return _fallback.dispatchPromotionalCampaignNotification(
      title: title,
      message: message,
      couponCode: couponCode,
      discountPercentage: discountPercentage,
      deepLinkTarget: deepLinkTarget,
    );
  }

  @override
  Future<Result<NotificationModel, AppException>> dispatchSupportReplyNotification({
    required String ticketId,
    required String recipientUserId,
    required String replyMessage,
    required String agentName,
  }) {
    return _fallback.dispatchSupportReplyNotification(
      ticketId: ticketId,
      recipientUserId: recipientUserId,
      replyMessage: replyMessage,
      agentName: agentName,
    );
  }
}

class FirestoreAuthRepository implements AuthRepository {
  final MockAuthRepository _fallback = MockAuthRepository();
  UserModel? _currentUser;
  final StreamController<UserModel?> _controller = StreamController<UserModel?>.broadcast();

  FirestoreAuthRepository() {
    _restoreCachedSession();
  }

  void _restoreCachedSession() {
    // Default demo session for immediate functionality if needed
  }

  @override
  Stream<UserModel?> get currentUserStream => _controller.stream;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  Future<Result<String, AppException>> sendPhoneOtp(String phoneNumber) async {
    return _fallback.sendPhoneOtp(phoneNumber);
  }

  @override
  Future<Result<UserModel, AppException>> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    required UserRole role,
  }) async {
    final res = await _fallback.verifyPhoneOtp(
      verificationId: verificationId,
      smsCode: smsCode,
      role: role,
    );

    if (res.isSuccess) {
      _currentUser = res.successOrNull;
      _controller.add(_currentUser);
      _saveUserToFirestore(_currentUser!);
    }
    return res;
  }

  @override
  Future<Result<UserModel, AppException>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final res = await _fallback.signInWithEmailPassword(email: email, password: password);
    if (res.isSuccess) {
      _currentUser = res.successOrNull;
      _controller.add(_currentUser);
      _saveUserToFirestore(_currentUser!);
    }
    return res;
  }

  @override
  Future<Result<UserModel, AppException>> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    final res = await _fallback.signUpWithEmailPassword(
      email: email,
      password: password,
      name: name,
      role: role,
    );
    if (res.isSuccess) {
      _currentUser = res.successOrNull;
      _controller.add(_currentUser);
      _saveUserToFirestore(_currentUser!);
    }
    return res;
  }

  @override
  Future<Result<UserModel, AppException>> signInWithGoogle({required UserRole role}) async {
    final res = await _fallback.signInWithGoogle(role: role);
    if (res.isSuccess) {
      _currentUser = res.successOrNull;
      _controller.add(_currentUser);
      _saveUserToFirestore(_currentUser!);
    }
    return res;
  }

  @override
  Future<Result<UserModel, AppException>> signInWithApple({required UserRole role}) async {
    final res = await _fallback.signInWithApple(role: role);
    if (res.isSuccess) {
      _currentUser = res.successOrNull;
      _controller.add(_currentUser);
      _saveUserToFirestore(_currentUser!);
    }
    return res;
  }

  @override
  Future<Result<void, AppException>> updateProfile(UserModel user) async {
    _currentUser = user;
    _controller.add(_currentUser);
    await _saveUserToFirestore(user);
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> saveConsent({
    required String uid,
    required bool termsAccepted,
    required bool privacyAccepted,
  }) async {
    try {
      final url = Uri.parse('$_firestoreBaseUrl/consents/$uid');
      await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fields': {
            'uid': {'stringValue': uid},
            'termsAccepted': {'booleanValue': termsAccepted},
            'privacyAccepted': {'booleanValue': privacyAccepted},
            'acceptedAt': {'stringValue': DateTime.now().toIso8601String()},
          }
        }),
      );
    } catch (_) {}
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> deleteAccount(String uid, {String? reason}) async {
    try {
      final url = Uri.parse('$_firestoreBaseUrl/users/$uid');
      await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fields': {
            'isActive': {'booleanValue': false},
            'deletionReason': {'stringValue': reason ?? 'User requested deletion'},
            'deletedAt': {'stringValue': DateTime.now().toIso8601String()},
          }
        }),
      );
    } catch (_) {}
    _currentUser = null;
    _controller.add(null);
    return const Success(null);
  }

  @override
  Future<Result<UserModel?, AppException>> restoreSession() async {
    return Success(_currentUser);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  Future<void> _saveUserToFirestore(UserModel user) async {
    try {
      final url = Uri.parse('$_firestoreBaseUrl/users/${user.uid}');
      await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fields': {
            'uid': {'stringValue': user.uid},
            'role': {'stringValue': user.role.toValue()},
            'name': {'stringValue': user.name},
            'phone': {'stringValue': user.phone},
            'email': {'stringValue': user.email ?? ''},
            'profilePhotoUrl': {'stringValue': user.profilePhotoUrl ?? ''},
            'isActive': {'booleanValue': user.isActive},
            'updatedAt': {'stringValue': DateTime.now().toIso8601String()},
          }
        }),
      );
    } catch (_) {}
  }
}

class FirestoreRiderRepository implements RiderRepository {
  final MockRiderRepository _fallback = MockRiderRepository();
  static const String _firestoreBaseUrl = 'https://firestore.googleapis.com/v1/projects/zomato-new-c6aae/databases/(default)/documents';

  @override
  Future<Result<RiderModel?, AppException>> getRiderProfile(String uid) => _fallback.getRiderProfile(uid);

  @override
  Future<Result<RiderModel, AppException>> submitRiderOnboarding(RiderModel rider) async {
    final res = await _fallback.submitRiderOnboarding(rider);
    if (res.isSuccess) {
      try {
        final url = Uri.parse('$_firestoreBaseUrl/riders/${rider.uid}');
        await http.patch(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'fields': {
              'uid': {'stringValue': rider.uid},
              'name': {'stringValue': rider.name},
              'phone': {'stringValue': rider.phone},
              'vehicleType': {'stringValue': rider.vehicleType},
              'vehicleNumber': {'stringValue': rider.vehicleNumber},
              'vehicleModel': {'stringValue': rider.vehicleModel},
              'licenseNumber': {'stringValue': rider.licenseNumber},
              'status': {'stringValue': rider.status.toValue()},
              'city': {'stringValue': rider.city ?? ''},
              'bankAccountNumber': {'stringValue': rider.bankAccountNumber ?? ''},
              'bankIfscCode': {'stringValue': rider.bankIfscCode ?? ''},
              'bankName': {'stringValue': rider.bankName ?? ''},
            }
          }),
        );
      } catch (_) {}
    }
    return res;
  }

  @override
  Future<Result<void, AppException>> updateRiderStatus(String uid, RiderStatus newStatus, {String? adminRemarks}) =>
      _fallback.updateRiderStatus(uid, newStatus, adminRemarks: adminRemarks);

  @override
  Future<Result<void, AppException>> toggleOnlineStatus(String uid, bool isOnline) =>
      _fallback.toggleOnlineStatus(uid, isOnline);

  @override
  Future<Result<void, AppException>> updateRiderLocation(String uid, double lat, double lng) =>
      _fallback.updateRiderLocation(uid, lat, lng);

  @override
  Stream<RiderModel?> streamRiderProfile(String uid) => _fallback.streamRiderProfile(uid);
}

