import 'dart:math';
import 'package:core/core.dart';
import 'package:models/models.dart';
import '../repositories/restaurant_repository.dart';

/// Sorting criteria for search results
enum SearchSortMode {
  relevance,
  distance,
  rating,
  fastestDelivery,
  costLowToHigh,
  costHighToLow;

  String toValue() => name;
}

/// Search and filtering parameters
class SearchFilter {
  final String? query;
  final String? cuisine;
  final bool? isVegOnly;
  final double? minRating;
  final double maxDistanceKm;
  final SearchSortMode sortMode;
  final int? maxPriceMinor;

  const SearchFilter({
    this.query,
    this.cuisine,
    this.isVegOnly,
    this.minRating,
    this.maxDistanceKm = 10.0,
    this.sortMode = SearchSortMode.relevance,
    this.maxPriceMinor,
  });

  SearchFilter copyWith({
    String? query,
    String? cuisine,
    bool? isVegOnly,
    double? minRating,
    double? maxDistanceKm,
    SearchSortMode? sortMode,
    int? maxPriceMinor,
  }) {
    return SearchFilter(
      query: query ?? this.query,
      cuisine: cuisine ?? this.cuisine,
      isVegOnly: isVegOnly ?? this.isVegOnly,
      minRating: minRating ?? this.minRating,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      sortMode: sortMode ?? this.sortMode,
      maxPriceMinor: maxPriceMinor ?? this.maxPriceMinor,
    );
  }
}

/// Restaurant match in search results
class RestaurantSearchResult {
  final RestaurantModel restaurant;
  final double distanceKm;
  final int deliveryTimeMinutes;
  final List<String> matchedTokens;

  const RestaurantSearchResult({
    required this.restaurant,
    required this.distanceKm,
    required this.deliveryTimeMinutes,
    required this.matchedTokens,
  });
}

/// Dish match in search results
class DishSearchResult {
  final MenuItemModel dish;
  final String restaurantId;
  final String restaurantName;
  final double restaurantRating;
  final double distanceKm;

  const DishSearchResult({
    required this.dish,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantRating,
    required this.distanceKm,
  });

  int get priceMinor => dish.priceMinor;
}

/// Unified search result container
class UnifiedSearchResults {
  final String query;
  final List<RestaurantSearchResult> restaurants;
  final List<DishSearchResult> dishes;
  final int totalCount;

  const UnifiedSearchResults({
    required this.query,
    required this.restaurants,
    required this.dishes,
    required this.totalCount,
  });
}

/// Abstract Search & Discovery Service interface
abstract class SearchDiscoveryService {
  Future<Result<List<RestaurantSearchResult>, AppException>> searchRestaurants({
    required String query,
    required double userLat,
    required double userLng,
    SearchFilter? filter,
  });

  Future<Result<List<DishSearchResult>, AppException>> searchDishes({
    required String query,
    required double userLat,
    required double userLng,
    SearchFilter? filter,
  });

  Future<Result<UnifiedSearchResults, AppException>> searchUnified({
    required String query,
    required double userLat,
    required double userLng,
    SearchFilter? filter,
  });

  Future<Result<List<String>, AppException>> getTrendingKeywords();

  Future<Result<List<String>, AppException>> getPopularCuisines();
}

/// Vendor-free Firestore-native Mock implementation
class MockSearchDiscoveryService implements SearchDiscoveryService {
  final RestaurantRepository restaurantRepo;

  MockSearchDiscoveryService({RestaurantRepository? restaurantRepo})
      : restaurantRepo = restaurantRepo ?? MockRestaurantRepository();

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * (pi / 180.0);
    final dLon = (lon2 - lon1) * (pi / 180.0);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * (pi / 180.0)) * cos(lat2 * (pi / 180.0)) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  int _calculateEtaMinutes(double distanceKm) {
    return max(15, ((distanceKm / 20.0) * 60).round() + 15);
  }

  @override
  Future<Result<List<RestaurantSearchResult>, AppException>> searchRestaurants({
    required String query,
    required double userLat,
    required double userLng,
    SearchFilter? filter,
  }) async {
    final res = await restaurantRepo.getNearbyRestaurants(lat: userLat, lng: userLng);
    if (res.isFailure) {
      return Failure(res.failureOrNull!);
    }

    final queryLower = query.trim().toLowerCase();
    final tokens = queryLower.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final currentFilter = filter ?? const SearchFilter();

    final results = <RestaurantSearchResult>[];

    for (final r in res.successOrNull!) {
      if (r.status != RestaurantStatus.approved) continue;

      final distKm = _haversineKm(userLat, userLng, r.lat, r.lng);
      if (distKm > currentFilter.maxDistanceKm) continue;

      if (currentFilter.minRating != null && r.rating < currentFilter.minRating!) {
        continue;
      }

      if (currentFilter.cuisine != null && currentFilter.cuisine!.isNotEmpty) {
        final matchesCuisine = r.cuisines.any((c) => c.toLowerCase() == currentFilter.cuisine!.toLowerCase());
        if (!matchesCuisine) continue;
      }

      // Match normalized name, description, and cuisines
      final nameLower = r.name.toLowerCase();
      final descLower = r.description.toLowerCase();
      final cuisinesLower = r.cuisines.map((c) => c.toLowerCase()).toList();

      final matched = <String>[];
      bool isMatch = tokens.isEmpty;

      for (final t in tokens) {
        if (nameLower.contains(t)) matched.add('name:$t');
        if (descLower.contains(t)) matched.add('desc:$t');
        if (cuisinesLower.any((c) => c.contains(t))) matched.add('cuisine:$t');
      }

      if (tokens.isNotEmpty && matched.isNotEmpty) {
        isMatch = true;
      }

      if (isMatch) {
        results.add(RestaurantSearchResult(
          restaurant: r,
          distanceKm: double.parse(distKm.toStringAsFixed(1)),
          deliveryTimeMinutes: _calculateEtaMinutes(distKm),
          matchedTokens: matched,
        ));
      }
    }

    // Apply sorting
    _sortRestaurants(results, currentFilter.sortMode);

    return Success(results);
  }

  void _sortRestaurants(List<RestaurantSearchResult> list, SearchSortMode mode) {
    switch (mode) {
      case SearchSortMode.distance:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
        break;
      case SearchSortMode.rating:
        list.sort((a, b) => b.restaurant.rating.compareTo(a.restaurant.rating));
        break;
      case SearchSortMode.fastestDelivery:
        list.sort((a, b) => a.deliveryTimeMinutes.compareTo(b.deliveryTimeMinutes));
        break;
      case SearchSortMode.relevance:
      default:
        // Rank by matched tokens count and rating
        list.sort((a, b) {
          final tokenDiff = b.matchedTokens.length.compareTo(a.matchedTokens.length);
          if (tokenDiff != 0) return tokenDiff;
          return b.restaurant.rating.compareTo(a.restaurant.rating);
        });
        break;
    }
  }

  @override
  Future<Result<List<DishSearchResult>, AppException>> searchDishes({
    required String query,
    required double userLat,
    required double userLng,
    SearchFilter? filter,
  }) async {
    final queryLower = query.trim().toLowerCase();
    final currentFilter = filter ?? const SearchFilter();

    final dishesRes = await restaurantRepo.searchDishes(query);
    if (dishesRes.isFailure) {
      return Failure(dishesRes.failureOrNull!);
    }

    final restRes = await restaurantRepo.getNearbyRestaurants(lat: userLat, lng: userLng);
    final restMap = {for (final r in (restRes.successOrNull ?? [])) r.id: r};

    final results = <DishSearchResult>[];

    for (final dish in dishesRes.successOrNull!) {
      if (currentFilter.isVegOnly == true && !dish.isVeg) continue;
      if (currentFilter.maxPriceMinor != null && dish.priceMinor > currentFilter.maxPriceMinor!) continue;

      final rest = restMap[dish.restaurantId];
      final restName = rest?.name ?? 'Spice Junction';
      final restRating = rest?.rating ?? 4.8;
      final distKm = rest != null ? _haversineKm(userLat, userLng, rest.lat, rest.lng) : 2.5;

      if (distKm > currentFilter.maxDistanceKm) continue;

      results.add(DishSearchResult(
        dish: dish,
        restaurantId: dish.restaurantId,
        restaurantName: restName,
        restaurantRating: restRating,
        distanceKm: double.parse(distKm.toStringAsFixed(1)),
      ));
    }

    // Sort dishes
    if (currentFilter.sortMode == SearchSortMode.costLowToHigh) {
      results.sort((a, b) => a.dish.priceMinor.compareTo(b.dish.priceMinor));
    } else if (currentFilter.sortMode == SearchSortMode.costHighToLow) {
      results.sort((a, b) => b.dish.priceMinor.compareTo(a.dish.priceMinor));
    } else if (currentFilter.sortMode == SearchSortMode.distance) {
      results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else {
      results.sort((a, b) => b.restaurantRating.compareTo(a.restaurantRating));
    }

    return Success(results);
  }

  @override
  Future<Result<UnifiedSearchResults, AppException>> searchUnified({
    required String query,
    required double userLat,
    required double userLng,
    SearchFilter? filter,
  }) async {
    final restFuture = searchRestaurants(query: query, userLat: userLat, userLng: userLng, filter: filter);
    final dishFuture = searchDishes(query: query, userLat: userLat, userLng: userLng, filter: filter);

    final results = await Future.wait([restFuture, dishFuture]);
    final restRes = results[0] as Result<List<RestaurantSearchResult>, AppException>;
    final dishRes = results[1] as Result<List<DishSearchResult>, AppException>;

    final restaurants = restRes.successOrNull ?? [];
    final dishes = dishRes.successOrNull ?? [];

    return Success(UnifiedSearchResults(
      query: query,
      restaurants: restaurants,
      dishes: dishes,
      totalCount: restaurants.length + dishes.length,
    ));
  }

  @override
  Future<Result<List<String>, AppException>> getTrendingKeywords() async {
    return const Success([
      'Hyderabadi Biryani',
      'Butter Chicken',
      'Paneer Tikka',
      'Masala Dosa',
      'Gulab Jamun',
      'Crispy Veg Burger',
      'Cold Coffee',
      'Shawarma',
    ]);
  }

  @override
  Future<Result<List<String>, AppException>> getPopularCuisines() async {
    return const Success([
      'Biryani',
      'North Indian',
      'South Indian',
      'Chinese',
      'Fast Food',
      'Desserts',
      'Beverages',
      'Italian',
    ]);
  }
}
