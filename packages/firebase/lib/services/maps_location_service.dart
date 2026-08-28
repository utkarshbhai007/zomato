import 'dart:math';
import 'package:core/core.dart';
import 'package:models/models.dart';
import '../repositories/restaurant_repository.dart';

/// Autocomplete prediction item
class PlacePrediction {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  const PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  Map<String, dynamic> toMap() => {
        'placeId': placeId,
        'description': description,
        'mainText': mainText,
        'secondaryText': secondaryText,
      };
}

/// Geocoding result
class GeocodingResult {
  final String formattedAddress;
  final double lat;
  final double lng;
  final String? placeId;
  final String? street;
  final String? sublocality;
  final String? city;
  final String? state;
  final String? postalCode;

  const GeocodingResult({
    required this.formattedAddress,
    required this.lat,
    required this.lng,
    this.placeId,
    this.street,
    this.sublocality,
    this.city,
    this.state,
    this.postalCode,
  });

  Map<String, dynamic> toMap() => {
        'formattedAddress': formattedAddress,
        'lat': lat,
        'lng': lng,
        'placeId': placeId,
        'street': street,
        'sublocality': sublocality,
        'city': city,
        'state': state,
        'postalCode': postalCode,
      };
}

/// Directions and Routing Result
class RouteDirectionResult {
  final double distanceKm;
  final int durationMinutes;
  final String etaFormatted;
  final List<Map<String, double>> polylinePoints;
  final List<String> navigationSteps;

  const RouteDirectionResult({
    required this.distanceKm,
    required this.durationMinutes,
    required this.etaFormatted,
    required this.polylinePoints,
    required this.navigationSteps,
  });

  Map<String, dynamic> toMap() => {
        'distanceKm': distanceKm,
        'durationMinutes': durationMinutes,
        'etaFormatted': etaFormatted,
        'polylinePoints': polylinePoints,
        'navigationSteps': navigationSteps,
      };
}

/// Rider GPS Telematics Update
class RiderLocationTelematics {
  final String riderId;
  final double lat;
  final double lng;
  final double accuracyMeters;
  final double headingDegrees;
  final double speedKmph;
  final DateTime timestamp;

  const RiderLocationTelematics({
    required this.riderId,
    required this.lat,
    required this.lng,
    this.accuracyMeters = 5.0,
    this.headingDegrees = 0.0,
    this.speedKmph = 0.0,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'riderId': riderId,
        'lat': lat,
        'lng': lng,
        'accuracyMeters': accuracyMeters,
        'headingDegrees': headingDegrees,
        'speedKmph': speedKmph,
        'timestamp': timestamp.toIso8601String(),
      };
}

/// Abstract Maps & Location Service interface
abstract class MapsLocationService {
  Future<Result<List<PlacePrediction>, AppException>> searchPlaces(String query);

  Future<Result<GeocodingResult, AppException>> geocodeAddress(String address);

  Future<Result<GeocodingResult, AppException>> reverseGeocode(double lat, double lng);

  Future<Result<RouteDirectionResult, AppException>> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  });

  double calculateHaversineDistanceKm(double lat1, double lon1, double lat2, double lon2);

  Future<Result<List<RestaurantModel>, AppException>> getDiscoverableRestaurants({
    required double userLat,
    required double userLng,
    double maxRadiusKm = 10.0,
  });

  Future<Result<RiderLocationTelematics, AppException>> updateRiderTelematics(RiderLocationTelematics telematics);

  Future<Result<bool, AppException>> requestLocationConsent({
    required UserRole role,
    bool isBackground = false,
  });
}

/// Production-ready mock implementation for unit testing and offline development
class MockMapsLocationService implements MapsLocationService {
  final RestaurantRepository restaurantRepo;

  final Map<String, RiderLocationTelematics> _riderTelematicsStore = {};

  MockMapsLocationService({RestaurantRepository? restaurantRepo})
      : restaurantRepo = restaurantRepo ?? MockRestaurantRepository();

  @override
  Future<Result<List<PlacePrediction>, AppException>> searchPlaces(String query) async {
    if (query.trim().isEmpty) {
      return const Success([]);
    }

    final queryLower = query.toLowerCase();
    final mockPlaces = [
      const PlacePrediction(
        placeId: 'place_indiranagar_100ft',
        description: '100 Feet Road, Indiranagar, Bengaluru, Karnataka, India',
        mainText: '100 Feet Road',
        secondaryText: 'Indiranagar, Bengaluru',
      ),
      const PlacePrediction(
        placeId: 'place_koramangala_5th',
        description: '5th Block, Koramangala, Bengaluru, Karnataka, India',
        mainText: '5th Block',
        secondaryText: 'Koramangala, Bengaluru',
      ),
      const PlacePrediction(
        placeId: 'place_mg_road',
        description: 'Mahatma Gandhi Road, Bengaluru, Karnataka, India',
        mainText: 'MG Road',
        secondaryText: 'Central Bengaluru',
      ),
      const PlacePrediction(
        placeId: 'place_whitefield_itpl',
        description: 'ITPL Main Road, Whitefield, Bengaluru, Karnataka, India',
        mainText: 'ITPL Main Road',
        secondaryText: 'Whitefield, Bengaluru',
      ),
      const PlacePrediction(
        placeId: 'place_hsr_layout_sec2',
        description: 'Sector 2, HSR Layout, Bengaluru, Karnataka, India',
        mainText: 'Sector 2',
        secondaryText: 'HSR Layout, Bengaluru',
      ),
    ];

    final matches = mockPlaces.where((p) => p.description.toLowerCase().contains(queryLower)).toList();
    return Success(matches.isNotEmpty ? matches : mockPlaces.take(2).toList());
  }

  @override
  Future<Result<GeocodingResult, AppException>> geocodeAddress(String address) async {
    if (address.trim().isEmpty) {
      return const Failure(ValidationException('Address cannot be empty.'));
    }

    return Success(GeocodingResult(
      formattedAddress: address,
      lat: 12.9716,
      lng: 77.5946,
      placeId: 'place_geo_${address.hashCode.abs()}',
      street: '100ft Road',
      sublocality: 'Indiranagar',
      city: 'Bengaluru',
      state: 'Karnataka',
      postalCode: '560038',
    ));
  }

  @override
  Future<Result<GeocodingResult, AppException>> reverseGeocode(double lat, double lng) async {
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      return const Failure(ValidationException('Coordinates out of geographic range.'));
    }

    return Success(GeocodingResult(
      formattedAddress: 'Indiranagar, Bengaluru, Karnataka 560038, India',
      lat: lat,
      lng: lng,
      placeId: 'place_rev_${lat.toStringAsFixed(3)}_${lng.toStringAsFixed(3)}',
      street: '100 Feet Road',
      sublocality: 'Indiranagar',
      city: 'Bengaluru',
      state: 'Karnataka',
      postalCode: '560038',
    ));
  }

  @override
  double calculateHaversineDistanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = (lat2 - lat1) * (pi / 180.0);
    final dLon = (lon2 - lon1) * (pi / 180.0);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * (pi / 180.0)) * cos(lat2 * (pi / 180.0)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  @override
  Future<Result<RouteDirectionResult, AppException>> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final distanceKm = calculateHaversineDistanceKm(originLat, originLng, destLat, destLng);
    // Average city delivery speed: 20 km/h + 5 min traffic padding
    final durationMinutes = max(5, ((distanceKm / 20.0) * 60).round() + 5);

    return Success(RouteDirectionResult(
      distanceKm: double.parse(distanceKm.toStringAsFixed(1)),
      durationMinutes: durationMinutes,
      etaFormatted: '$durationMinutes mins',
      polylinePoints: [
        {'lat': originLat, 'lng': originLng},
        {'lat': (originLat + destLat) / 2, 'lng': (originLng + destLng) / 2},
        {'lat': destLat, 'lng': destLng},
      ],
      navigationSteps: [
        'Head northeast towards main junction',
        'Turn right onto 100ft Road',
        'Proceed straight for ${(distanceKm * 0.7).toStringAsFixed(1)} km',
        'Destination will be on the left',
      ],
    ));
  }

  @override
  Future<Result<List<RestaurantModel>, AppException>> getDiscoverableRestaurants({
    required double userLat,
    required double userLng,
    double maxRadiusKm = 10.0,
  }) async {
    final allRes = await restaurantRepo.getNearbyRestaurants(lat: userLat, lng: userLng);
    if (allRes.isFailure) {
      return Failure(allRes.failureOrNull!);
    }

    final list = allRes.successOrNull!;
    // Filter strictly for approved restaurants within operational distance radius
    final discoverable = list.where((r) {
      final isApproved = r.status == RestaurantStatus.approved;
      if (!isApproved) return false;

      final dist = calculateHaversineDistanceKm(userLat, userLng, r.lat, r.lng);
      return dist <= maxRadiusKm;
    }).toList();

    return Success(discoverable);
  }

  @override
  Future<Result<RiderLocationTelematics, AppException>> updateRiderTelematics(RiderLocationTelematics telematics) async {
    if (telematics.lat < -90 || telematics.lat > 90 || telematics.lng < -180 || telematics.lng > 180) {
      return const Failure(ValidationException('Coordinates out of geographic range.'));
    }

    _riderTelematicsStore[telematics.riderId] = telematics;
    return Success(telematics);
  }

  @override
  Future<Result<bool, AppException>> requestLocationConsent({
    required UserRole role,
    bool isBackground = false,
  }) async {
    // Background tracking is strictly restricted to riders on duty
    if (isBackground && role != UserRole.rider) {
      return const Failure(ValidationException('Background location is restricted exclusively to active delivery partners.'));
    }
    return const Success(true);
  }
}
