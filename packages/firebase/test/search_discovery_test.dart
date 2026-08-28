import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 23: Search & Discovery Engine Tests', () {
    late SearchDiscoveryService searchService;
    late RestaurantRepository restaurantRepo;

    const double userLat = 12.9716;
    const double userLng = 77.5946;

    setUp(() {
      restaurantRepo = MockRestaurantRepository();
      searchService = MockSearchDiscoveryService(restaurantRepo: restaurantRepo);
    });

    test('1. Restaurant Name Search: Matches normalized search tokens', () async {
      final res = await searchService.searchRestaurants(
        query: 'spice junction',
        userLat: userLat,
        userLng: userLng,
      );

      expect(res.isSuccess, isTrue);
      final results = res.successOrNull!;
      expect(results, isNotEmpty);
      expect(results.any((r) => r.restaurant.name.toLowerCase().contains('spice junction')), isTrue);
      expect(results.first.distanceKm, greaterThanOrEqualTo(0.0));
      expect(results.first.deliveryTimeMinutes, greaterThanOrEqualTo(15));
    });

    test('2. Cuisine Search: Discovers restaurants by cuisine specialization', () async {
      final res = await searchService.searchRestaurants(
        query: 'biryani',
        userLat: userLat,
        userLng: userLng,
      );

      expect(res.isSuccess, isTrue);
      final results = res.successOrNull!;
      expect(results, isNotEmpty);
      expect(results.every((r) => r.restaurant.cuisines.any((c) => c.toLowerCase().contains('biryani'))), isTrue);
    });

    test('3. Dish Search: Matches dishes across menu item catalog', () async {
      final res = await searchService.searchDishes(
        query: 'dum biryani',
        userLat: userLat,
        userLng: userLng,
      );

      expect(res.isSuccess, isTrue);
      final dishes = res.successOrNull!;
      expect(dishes, isNotEmpty);
      expect(dishes.any((d) => d.dish.name.toLowerCase().contains('biryani')), isTrue);
      expect(dishes.first.restaurantName, isNotEmpty);
      expect(dishes.first.priceMinor, greaterThan(0));
    });

    test('4. Dietary Filter: Filters dishes strictly for Vegetarian options', () async {
      final res = await searchService.searchDishes(
        query: 'biryani',
        userLat: userLat,
        userLng: userLng,
        filter: const SearchFilter(isVegOnly: true),
      );

      expect(res.isSuccess, isTrue);
      final dishes = res.successOrNull!;
      for (final d in dishes) {
        expect(d.dish.isVeg, isTrue);
      }
    });

    test('5. Geospatial Filter: Excludes restaurants outside maximum delivery radius', () async {
      final res = await searchService.searchRestaurants(
        query: '',
        userLat: userLat,
        userLng: userLng,
        filter: const SearchFilter(maxDistanceKm: 2.0),
      );

      expect(res.isSuccess, isTrue);
      final results = res.successOrNull!;
      for (final r in results) {
        expect(r.distanceKm, lessThanOrEqualTo(2.0));
      }
    });

    test('6. Multi-Criteria Sorting: Correctly sorts by rating and distance', () async {
      // Sort by rating descending
      final ratingRes = await searchService.searchRestaurants(
        query: '',
        userLat: userLat,
        userLng: userLng,
        filter: const SearchFilter(sortMode: SearchSortMode.rating),
      );
      expect(ratingRes.isSuccess, isTrue);
      final ratingList = ratingRes.successOrNull!;
      if (ratingList.length >= 2) {
        expect(ratingList[0].restaurant.rating, greaterThanOrEqualTo(ratingList[1].restaurant.rating));
      }

      // Sort by distance ascending
      final distRes = await searchService.searchRestaurants(
        query: '',
        userLat: userLat,
        userLng: userLng,
        filter: const SearchFilter(sortMode: SearchSortMode.distance),
      );
      expect(distRes.isSuccess, isTrue);
      final distList = distRes.successOrNull!;
      if (distList.length >= 2) {
        expect(distList[0].distanceKm, lessThanOrEqualTo(distList[1].distanceKm));
      }
    });

    test('7. Unified Search: Returns paired restaurants and menu dishes for single query', () async {
      final res = await searchService.searchUnified(
        query: 'biryani',
        userLat: userLat,
        userLng: userLng,
      );

      expect(res.isSuccess, isTrue);
      final unified = res.successOrNull!;
      expect(unified.query, equals('biryani'));
      expect(unified.totalCount, greaterThan(0));
      expect(unified.restaurants, isNotEmpty);
      expect(unified.dishes, isNotEmpty);
    });

    test('8. Discovery Suggestions: Returns trending keywords and popular cuisines', () async {
      final trendsRes = await searchService.getTrendingKeywords();
      expect(trendsRes.isSuccess, isTrue);
      expect(trendsRes.successOrNull!, isNotEmpty);
      expect(trendsRes.successOrNull!, contains('Hyderabadi Biryani'));

      final cuisinesRes = await searchService.getPopularCuisines();
      expect(cuisinesRes.isSuccess, isTrue);
      expect(cuisinesRes.successOrNull!, isNotEmpty);
      expect(cuisinesRes.successOrNull!, contains('North Indian'));
    });
  });
}
