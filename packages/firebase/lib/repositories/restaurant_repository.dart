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
}

class MockRestaurantRepository implements RestaurantRepository {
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
}
