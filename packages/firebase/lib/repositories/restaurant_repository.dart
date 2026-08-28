import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class RestaurantRepository {
  Future<Result<List<RestaurantModel>, AppException>> getNearbyRestaurants({
    required double lat,
    required double lng,
    String? searchQuery,
    String? cuisineFilter,
    bool? isVegOnly,
  });

  Future<Result<RestaurantModel, AppException>> getRestaurantById(String id);
  Future<Result<void, AppException>> createOrUpdateRestaurant(RestaurantModel restaurant);
  Future<Result<RestaurantModel, AppException>> submitRestaurantOnboarding(RestaurantModel restaurant);
  Future<Result<RestaurantModel?, AppException>> getOwnerRestaurant(String ownerId);
  Future<Result<void, AppException>> updateRestaurantStatus(String restaurantId, RestaurantStatus newStatus, {String? adminRemarks});
  Future<Result<List<MenuItemModel>, AppException>> getRestaurantMenuItems(String restaurantId);
  Future<Result<MenuItemModel, AppException>> addMenuItem(MenuItemModel item);
  Future<Result<void, AppException>> updateMenuItem(MenuItemModel item);
  Future<Result<void, AppException>> deleteMenuItem(String itemId);
  Future<Result<void, AppException>> bulkUpdateAvailability(String restaurantId, {String? categoryId, required bool isAvailable});
  Future<Result<List<CategoryModel>, AppException>> getCategories(String restaurantId);
  Future<Result<CategoryModel, AppException>> addCategory(CategoryModel category);
  Future<Result<void, AppException>> updateCategory(CategoryModel category);
  Future<Result<void, AppException>> deleteCategory(String categoryId);
  Future<Result<List<MenuItemModel>, AppException>> searchDishes(String query);
  Stream<List<MenuItemModel>> streamRestaurantMenuItems(String restaurantId);
}

class MockRestaurantRepository implements RestaurantRepository {
  static final MockRestaurantRepository _instance = MockRestaurantRepository._internal();
  factory MockRestaurantRepository() => _instance;

  final List<RestaurantModel> _restaurants = [
    const RestaurantModel(
      id: 'rest_1',
      ownerId: 'owner_1',
      name: 'Spice Junction Biryani & Curry',
      description: 'Authentic Hyderabadi Biryani, Kebabs & North Indian Thalis',
      cuisines: ['Biryani', 'North Indian', 'Kebabs'],
      lat: 12.9716,
      lng: 77.5946,
      address: '100 Feet Road, Indiranagar, Bengaluru',
      status: RestaurantStatus.approved,
      openingTime: '08:00',
      closingTime: '23:30',
      rating: 4.6,
      reviewCount: 420,
      fssaiLicense: '11223344556677',
      logoUrl: 'https://images.unsplash.com/photo-1589302168068-964664d93dc0',
      bannerUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8',
    ),
    const RestaurantModel(
      id: 'rest_2',
      ownerId: 'owner_2',
      name: 'Green Leaf Pure Veg Treat',
      description: 'Pure Vegetarian South Indian Tiffins, Dosa & Paneer Specialties',
      cuisines: ['South Indian', 'Pure Veg', 'Chinese'],
      lat: 12.9720,
      lng: 77.5950,
      address: 'MG Road, Bengaluru',
      status: RestaurantStatus.approved,
      openingTime: '07:00',
      closingTime: '22:30',
      rating: 4.8,
      reviewCount: 890,
      fssaiLicense: '99887766554433',
      logoUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd',
      bannerUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999',
    ),
  ];

  final List<MenuItemModel> _menuItems = [
    const MenuItemModel(
      id: 'item_biryani_chicken',
      restaurantId: 'rest_1',
      categoryId: 'cat_biryani',
      name: 'Special Chicken Dum Biryani',
      description: 'Slow-cooked aromatic basmati rice with juicy chicken',
      priceMinor: 32000,
      isVeg: false,
      isAvailable: true,
      isBestseller: true,
    ),
    const MenuItemModel(
      id: 'item_paneer_biryani',
      restaurantId: 'rest_1',
      categoryId: 'cat_biryani',
      name: 'Paneer Tikka Biryani',
      description: 'Chargrilled paneer in spicy tandoori masala',
      priceMinor: 28000,
      isVeg: true,
      isAvailable: true,
    ),
    const MenuItemModel(
      id: 'item_butter_naan',
      restaurantId: 'rest_1',
      categoryId: 'cat_breads',
      name: 'Garlic Butter Naan',
      description: 'Clay-oven naan with garlic butter',
      priceMinor: 6000,
      isVeg: true,
      isAvailable: true,
    ),
  ];

  final StreamController<List<MenuItemModel>> _menuStreamController = StreamController<List<MenuItemModel>>.broadcast();

  MockRestaurantRepository._internal();

  @override
  Future<Result<List<RestaurantModel>, AppException>> getNearbyRestaurants({
    required double lat,
    required double lng,
    String? searchQuery,
    String? cuisineFilter,
    bool? isVegOnly,
  }) async {
    var result = List<RestaurantModel>.from(_restaurants);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result.where((r) =>
        r.name.toLowerCase().contains(q) ||
        r.cuisines.any((c) => c.toLowerCase().contains(q))
      ).toList();
    }

    if (cuisineFilter != null && cuisineFilter.isNotEmpty) {
      result = result.where((r) => r.cuisines.contains(cuisineFilter)).toList();
    }

    return Success(result);
  }

  @override
  Future<Result<RestaurantModel, AppException>> getRestaurantById(String id) async {
    final restaurant = _restaurants.firstWhere(
      (r) => r.id == id,
      orElse: () => _restaurants.first,
    );
    return Success(restaurant);
  }

  @override
  Future<Result<void, AppException>> createOrUpdateRestaurant(RestaurantModel restaurant) async {
    final index = _restaurants.indexWhere((r) => r.id == restaurant.id);
    if (index >= 0) {
      _restaurants[index] = restaurant;
    } else {
      _restaurants.add(restaurant);
    }
    return const Success(null);
  }

  @override
  Future<Result<RestaurantModel, AppException>> submitRestaurantOnboarding(RestaurantModel restaurant) async {
    final index = _restaurants.indexWhere((r) => r.id == restaurant.id || r.ownerId == restaurant.ownerId);
    if (index >= 0) {
      _restaurants[index] = restaurant;
    } else {
      _restaurants.add(restaurant);
    }
    return Success(restaurant);
  }

  @override
  Future<Result<RestaurantModel?, AppException>> getOwnerRestaurant(String ownerId) async {
    final match = _restaurants.firstWhere(
      (r) => r.ownerId == ownerId,
      orElse: () => _restaurants.firstWhere((r) => r.id == 'rest_1'),
    );
    return Success(match);
  }

  @override
  Future<Result<void, AppException>> updateRestaurantStatus(String restaurantId, RestaurantStatus newStatus, {String? adminRemarks}) async {
    final index = _restaurants.indexWhere((r) => r.id == restaurantId);
    if (index >= 0) {
      final existing = _restaurants[index];
      _restaurants[index] = RestaurantModel(
        id: existing.id,
        ownerId: existing.ownerId,
        name: existing.name,
        description: existing.description,
        cuisines: existing.cuisines,
        lat: existing.lat,
        lng: existing.lng,
        address: existing.address,
        status: newStatus,
        openingTime: existing.openingTime,
        closingTime: existing.closingTime,
        rating: existing.rating,
        reviewCount: existing.reviewCount,
        commissionRate: existing.commissionRate,
        logoUrl: existing.logoUrl,
        bannerUrl: existing.bannerUrl,
        fssaiLicense: existing.fssaiLicense,
        gstNumber: existing.gstNumber,
        contactPhone: existing.contactPhone,
        ownerEmail: existing.ownerEmail,
        bankAccountNumber: existing.bankAccountNumber,
        bankIfscCode: existing.bankIfscCode,
        bankAccountName: existing.bankAccountName,
        fssaiDocumentUrl: existing.fssaiDocumentUrl,
        gstDocumentUrl: existing.gstDocumentUrl,
        holidays: existing.holidays,
        adminRemarks: adminRemarks ?? existing.adminRemarks,
      );
    }
    return const Success(null);
  }

  final List<CategoryModel> _categories = [
    const CategoryModel(id: 'cat_biryani', restaurantId: 'rest_1', name: 'Biryani Specials', sortOrder: 1),
    const CategoryModel(id: 'cat_starters', restaurantId: 'rest_1', name: 'Tandoori Starters', sortOrder: 2),
    const CategoryModel(id: 'cat_curries', restaurantId: 'rest_1', name: 'Rich Curries', sortOrder: 3),
    const CategoryModel(id: 'cat_breads', restaurantId: 'rest_1', name: 'Breads & Rotis', sortOrder: 4),
    const CategoryModel(id: 'cat_desserts', restaurantId: 'rest_1', name: 'Desserts', sortOrder: 5),
    const CategoryModel(id: 'cat_beverages', restaurantId: 'rest_1', name: 'Beverages', sortOrder: 6),
  ];

  @override
  Future<Result<List<MenuItemModel>, AppException>> getRestaurantMenuItems(String restaurantId) async {
    final items = _menuItems.where((i) => i.restaurantId == restaurantId || restaurantId == 'all').toList();
    return Success(items);
  }

  @override
  Future<Result<MenuItemModel, AppException>> addMenuItem(MenuItemModel item) async {
    _menuItems.add(item);
    _menuStreamController.add(List.from(_menuItems));
    return Success(item);
  }

  @override
  Future<Result<void, AppException>> updateMenuItem(MenuItemModel item) async {
    final idx = _menuItems.indexWhere((i) => i.id == item.id);
    if (idx >= 0) {
      _menuItems[idx] = item;
    } else {
      _menuItems.add(item);
    }
    _menuStreamController.add(List.from(_menuItems));
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> deleteMenuItem(String itemId) async {
    _menuItems.removeWhere((i) => i.id == itemId);
    _menuStreamController.add(List.from(_menuItems));
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> bulkUpdateAvailability(String restaurantId, {String? categoryId, required bool isAvailable}) async {
    for (int i = 0; i < _menuItems.length; i++) {
      final item = _menuItems[i];
      if (item.restaurantId == restaurantId || restaurantId == 'all') {
        if (categoryId == null || item.categoryId == categoryId) {
          _menuItems[i] = MenuItemModel(
            id: item.id,
            restaurantId: item.restaurantId,
            categoryId: item.categoryId,
            name: item.name,
            description: item.description,
            priceMinor: item.priceMinor,
            isVeg: item.isVeg,
            isAvailable: isAvailable,
            isBestseller: item.isBestseller,
            imageUrl: item.imageUrl,
            addOnGroups: item.addOnGroups,
          );
        }
      }
    }
    _menuStreamController.add(List.from(_menuItems));
    return const Success(null);
  }

  @override
  Future<Result<List<CategoryModel>, AppException>> getCategories(String restaurantId) async {
    final list = _categories.where((c) => c.restaurantId == restaurantId || restaurantId == 'all').toList();
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return Success(list);
  }

  @override
  Future<Result<CategoryModel, AppException>> addCategory(CategoryModel category) async {
    _categories.add(category);
    return Success(category);
  }

  @override
  Future<Result<void, AppException>> updateCategory(CategoryModel category) async {
    final idx = _categories.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      _categories[idx] = category;
    } else {
      _categories.add(category);
    }
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> deleteCategory(String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId);
    return const Success(null);
  }

  @override
  Future<Result<List<MenuItemModel>, AppException>> searchDishes(String query) async {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return const Success([]);
    final matches = _menuItems.where((item) =>
      item.name.toLowerCase().contains(lower) ||
      item.description.toLowerCase().contains(lower) ||
      item.categoryId.toLowerCase().contains(lower)
    ).toList();
    return Success(matches);
  }

  @override
  Stream<List<MenuItemModel>> streamRestaurantMenuItems(String restaurantId) {
    return _menuStreamController.stream.map((list) => list.where((i) => i.restaurantId == restaurantId || restaurantId == 'all').toList());
  }
}
