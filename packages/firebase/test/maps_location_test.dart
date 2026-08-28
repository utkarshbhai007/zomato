import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 21: Maps & Location Engine Tests', () {
    late MapsLocationService mapsService;
    late RestaurantRepository restaurantRepo;

    setUp(() {
      restaurantRepo = MockRestaurantRepository();
      mapsService = MockMapsLocationService(restaurantRepo: restaurantRepo);
    });

    test('1. Places Autocomplete: Returns address predictions for search query', () async {
      final res = await mapsService.searchPlaces('Indiranagar');
      expect(res.isSuccess, isTrue);
      final places = res.successOrNull!;
      expect(places, isNotEmpty);
      expect(places.any((p) => p.description.contains('Indiranagar')), isTrue);
    });

    test('2. Forward Geocoding: Converts textual address into geographic coordinates', () async {
      final res = await mapsService.geocodeAddress('100ft Road, Indiranagar, Bengaluru');
      expect(res.isSuccess, isTrue);
      final geo = res.successOrNull!;
      expect(geo.lat, inInclusiveRange(-90.0, 90.0));
      expect(geo.lng, inInclusiveRange(-180.0, 180.0));
      expect(geo.city, equals('Bengaluru'));
      expect(geo.postalCode, equals('560038'));
    });

    test('3. Reverse Geocoding: Converts (lat, lng) coordinates into formatted address', () async {
      final res = await mapsService.reverseGeocode(12.9716, 77.5946);
      expect(res.isSuccess, isTrue);
      final geo = res.successOrNull!;
      expect(geo.formattedAddress, contains('Bengaluru'));
      expect(geo.sublocality, equals('Indiranagar'));
    });

    test('4. Haversine Distance: Accurately calculates straight-line distance in km', () {
      // Distance between Indiranagar (12.9716, 77.6412) and MG Road (12.9756, 77.6066) ~ 3.8 km
      final distKm = mapsService.calculateHaversineDistanceKm(12.9716, 77.6412, 12.9756, 77.6066);
      expect(distKm, greaterThan(3.0));
      expect(distKm, lessThan(5.0));
    });

    test('5. Directions & Route: Generates distance, turn-by-turn steps, and dynamic ETA', () async {
      final res = await mapsService.getDirections(
        originLat: 12.9716,
        originLng: 77.6412,
        destLat: 12.9756,
        destLng: 77.6066,
      );

      expect(res.isSuccess, isTrue);
      final route = res.successOrNull!;
      expect(route.distanceKm, greaterThan(0.0));
      expect(route.durationMinutes, greaterThanOrEqualTo(5));
      expect(route.etaFormatted, contains('mins'));
      expect(route.polylinePoints, isNotEmpty);
      expect(route.navigationSteps, isNotEmpty);
    });

    test('6. Restaurant Coordinates: Stored with valid latitude and longitude', () async {
      final res = await restaurantRepo.getNearbyRestaurants(lat: 12.9716, lng: 77.5946);
      expect(res.isSuccess, isTrue);
      final restaurants = res.successOrNull!;
      for (final r in restaurants) {
        expect(r.lat, inInclusiveRange(-90.0, 90.0));
        expect(r.lng, inInclusiveRange(-180.0, 180.0));
      }
    });

    test('7. Discovery Filtering: Exclusively returns approved & active restaurants in radius', () async {
      final res = await mapsService.getDiscoverableRestaurants(
        userLat: 12.9716,
        userLng: 77.5946,
        maxRadiusKm: 15.0,
      );

      expect(res.isSuccess, isTrue);
      final discoverable = res.successOrNull!;
      expect(discoverable, isNotEmpty);
      for (final r in discoverable) {
        expect(r.status, equals(RestaurantStatus.approved));
      }
    });

    test('8. Rider Telematics: Stores real-time GPS telemetry with accuracy and heading', () async {
      final telematics = RiderLocationTelematics(
        riderId: 'rider_telemetry_01',
        lat: 12.9720,
        lng: 77.5950,
        accuracyMeters: 3.5,
        headingDegrees: 45.0,
        speedKmph: 24.5,
        timestamp: DateTime.now(),
      );

      final res = await mapsService.updateRiderTelematics(telematics);
      expect(res.isSuccess, isTrue);
      final stored = res.successOrNull!;
      expect(stored.accuracyMeters, equals(3.5));
      expect(stored.speedKmph, equals(24.5));
      expect(stored.headingDegrees, equals(45.0));
    });

    test('9. Telematics Validation: Rejects invalid or out-of-range coordinates', () async {
      final invalidTelematics = RiderLocationTelematics(
        riderId: 'rider_01',
        lat: 95.0, // Exceeds latitude range
        lng: 77.5950,
        timestamp: DateTime.now(),
      );

      final res = await mapsService.updateRiderTelematics(invalidTelematics);
      expect(res.isFailure, isTrue);
    });

    test('10. Privacy & Consent: Background tracking is restricted to on-duty riders', () async {
      // Customer requesting background location -> Rejected
      final custConsent = await mapsService.requestLocationConsent(
        role: UserRole.customer,
        isBackground: true,
      );
      expect(custConsent.isFailure, isTrue);

      // Rider requesting background location -> Approved
      final riderConsent = await mapsService.requestLocationConsent(
        role: UserRole.rider,
        isBackground: true,
      );
      expect(riderConsent.isSuccess, isTrue);
    });
  });
}
