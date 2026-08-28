import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 29: Performance Requirements Tests', () {
    late CacheManager cacheManager;
    late LocationThrottler locationThrottler;
    late PerformanceMonitoringService perfService;

    setUp(() {
      cacheManager = CacheManager();
      cacheManager.clear();
      locationThrottler = LocationThrottler();
      perfService = MockPerformanceMonitoringService();
    });

    test('1. In-Memory TTL Cache: Stores, retrieves, and increments cache hit counters', () async {
      // 1. Initial get misses
      final miss = cacheManager.get<String>('restaurant_101');
      expect(miss, isNull);
      expect(cacheManager.misses, equals(1));

      // 2. Set with 5 min TTL
      cacheManager.set<String>('restaurant_101', 'Empire Restaurant Menu Data');
      expect(cacheManager.size, equals(1));

      // 3. Subsequent get hits
      final hit = cacheManager.get<String>('restaurant_101');
      expect(hit, equals('Empire Restaurant Menu Data'));
      expect(cacheManager.hits, equals(1));

      // 4. getOrFetch utility
      int fetchCalls = 0;
      final data = await cacheManager.getOrFetch<String>('restaurant_101', () async {
        fetchCalls++;
        return 'Fetched from DB';
      });

      expect(data, equals('Empire Restaurant Menu Data'));
      expect(fetchCalls, equals(0)); // Did not call fetcher because cache was valid
    });

    test('2. Cache Invalidation: Supports single key and prefix-based batch invalidation', () {
      cacheManager.set('menu_rest_1_cat_1', 'Starters');
      cacheManager.set('menu_rest_1_cat_2', 'Main Course');
      cacheManager.set('menu_rest_2_cat_1', 'Desserts');

      expect(cacheManager.size, equals(3));

      // Invalidate all categories for restaurant 1
      cacheManager.invalidatePrefix('menu_rest_1_');

      expect(cacheManager.size, equals(1));
      expect(cacheManager.get('menu_rest_1_cat_1'), isNull);
      expect(cacheManager.get('menu_rest_2_cat_1'), equals('Desserts'));
    });

    test('3. Bounded Pagination: Enforces bounds (limit 20, max 50) and generates cursor keys', () {
      final allItems = List.generate(55, (i) => 'Item_$i');

      // Page 1 (limit 20)
      final page1 = PaginatedResult.fromList(
        allItems: allItems,
        params: const PaginationParams(limit: 20),
        cursorExtractor: (item) => item,
      );

      expect(page1.items.length, equals(20));
      expect(page1.hasMore, isTrue);
      expect(page1.nextCursor, equals('Item_19'));
      expect(page1.totalCount, equals(55));

      // Page 2 (limit 20 with cursor)
      final page2 = PaginatedResult.fromList(
        allItems: allItems,
        params: PaginationParams(limit: 20, cursor: page1.nextCursor),
        cursorExtractor: (item) => item,
      );

      expect(page2.items.length, equals(20));
      expect(page2.items.first, equals('Item_20'));
      expect(page2.hasMore, isTrue);
      expect(page2.nextCursor, equals('Item_39'));

      // Page 3 (final 15 items)
      final page3 = PaginatedResult.fromList(
        allItems: allItems,
        params: PaginationParams(limit: 20, cursor: page2.nextCursor),
        cursorExtractor: (item) => item,
      );

      expect(page3.items.length, equals(15));
      expect(page3.items.first, equals('Item_40'));
      expect(page3.hasMore, isFalse);
      expect(page3.nextCursor, isNull);
    });

    test('4. Image Optimizer: Downscales dimensions and calculates target file size constraints', () {
      // 1. Oversized image (4000 x 3000 px) downscaled to max 1200 x 900 px
      final targetDims = ImageOptimizer.calculateTargetDimensions(
        4000,
        3000,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      expect(targetDims.width, equals(1200));
      expect(targetDims.height, equals(900));

      // 2. Avatar downscaled to 400x400
      final avatarDims = ImageOptimizer.calculateTargetDimensions(
        1000,
        1000,
        maxWidth: ImageOptimizationConfig.avatar.maxWidth,
        maxHeight: ImageOptimizationConfig.avatar.maxHeight,
      );

      expect(avatarDims.width, equals(400));
      expect(avatarDims.height, equals(400));

      // 3. File size validation (< 500 KB)
      expect(ImageOptimizer.isValidFileSize(400 * 1024), isTrue);
      expect(ImageOptimizer.isValidFileSize(2 * 1024 * 1024), isFalse);
    });

    test('5. Location Throttler (Active Delivery): Suppresses stationary GPS jitter (<10m / <5s)', () {
      final now = DateTime.now();

      // 1. First GPS fix -> Emits
      final firstPoint = locationThrottler.shouldEmitLocationUpdate(
        newLat: 12.9716,
        newLng: 77.5946,
        timestamp: now,
        isActiveDelivery: true,
      );
      expect(firstPoint, isTrue);

      // 2. Rapid update after 2s (< 5s interval) -> Dropped
      final rapidPoint = locationThrottler.shouldEmitLocationUpdate(
        newLat: 12.97165,
        newLng: 77.59465,
        timestamp: now.add(const Duration(seconds: 2)),
        isActiveDelivery: true,
      );
      expect(rapidPoint, isFalse);

      // 3. Stationary update after 6s but movement < 10m -> Dropped
      final stationaryPoint = locationThrottler.shouldEmitLocationUpdate(
        newLat: 12.971601, // ~0.1 meter movement
        newLng: 77.594601,
        timestamp: now.add(const Duration(seconds: 6)),
        isActiveDelivery: true,
      );
      expect(stationaryPoint, isFalse);

      // 4. Significant movement (>100m) after 6s -> Emits
      final movingPoint = locationThrottler.shouldEmitLocationUpdate(
        newLat: 12.9730, // ~150 meters movement
        newLng: 77.5950,
        timestamp: now.add(const Duration(seconds: 6)),
        isActiveDelivery: true,
      );
      expect(movingPoint, isTrue);
    });

    test('6. Location Throttler (Idle State): Enforces longer 30s heartbeat interval', () {
      final now = DateTime.now();

      // 1. First fix
      locationThrottler.shouldEmitLocationUpdate(
        newLat: 12.9716,
        newLng: 77.5946,
        timestamp: now,
        isActiveDelivery: false,
      );

      // 2. Update after 10s on idle duty -> Dropped (requires 30s)
      final idleDrop = locationThrottler.shouldEmitLocationUpdate(
        newLat: 12.9730,
        newLng: 77.5950,
        timestamp: now.add(const Duration(seconds: 10)),
        isActiveDelivery: false,
      );
      expect(idleDrop, isFalse);

      // 3. Update after 35s on idle duty -> Emits
      final idleEmit = locationThrottler.shouldEmitLocationUpdate(
        newLat: 12.9730,
        newLng: 77.5950,
        timestamp: now.add(const Duration(seconds: 35)),
        isActiveDelivery: false,
      );
      expect(idleEmit, isTrue);
    });

    test('7. Performance & Telemetry Tracing: Records custom spans, metrics and error breadcrumbs', () {
      // 1. Start cold start trace
      perfService.startTrace('cold_start');
      perfService.putMetric('cold_start', 'init_plugins_ms', 120);
      perfService.setAttribute('cold_start', 'device_model', 'Pixel 8');
      perfService.stopTrace('cold_start');

      // 2. Start restaurant feed query trace
      final feedTrace = perfService.startTrace('restaurant_feed_query');
      feedTrace.incrementMetric('items_loaded', 20);
      feedTrace.putMetric('cache_hit', 1);
      perfService.stopTrace('restaurant_feed_query');

      // 3. Record breadcrumb
      perfService.recordBreadcrumb('User added item to cart', data: {'item_id': 'dish_101', 'qty': 2});

      expect(perfService.completedTraces.length, equals(2));
      expect(perfService.completedTraces.first.name, equals('cold_start'));
      expect(perfService.completedTraces.first.metrics['init_plugins_ms'], equals(120));
      expect(perfService.completedTraces.first.attributes['device_model'], equals('Pixel 8'));

      expect(perfService.breadcrumbs.length, equals(1));
      expect(perfService.breadcrumbs.first, contains('User added item to cart'));
    });
  });
}
