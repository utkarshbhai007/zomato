import 'dart:math';

/// Adaptive GPS telematics throttler for rider delivery tracking.
/// Prevents excessive Firestore writes and battery drain by filtering out GPS jitter
/// and applying intelligent time/distance thresholds.
class LocationThrottler {
  final double minDistanceMeters;
  final int activeDeliveryIntervalSeconds;
  final int idleIntervalSeconds;

  double? _lastLat;
  double? _lastLng;
  DateTime? _lastTimestamp;

  LocationThrottler({
    this.minDistanceMeters = 10.0,
    this.activeDeliveryIntervalSeconds = 5,
    this.idleIntervalSeconds = 30,
  });

  double? get lastLat => _lastLat;
  double? get lastLng => _lastLng;
  DateTime? get lastTimestamp => _lastTimestamp;

  /// Determines whether a new raw GPS point should trigger a Firestore update.
  bool shouldEmitLocationUpdate({
    required double newLat,
    required double newLng,
    required DateTime timestamp,
    bool isActiveDelivery = true,
  }) {
    // 1. First point always emits
    if (_lastLat == null || _lastLng == null || _lastTimestamp == null) {
      _record(newLat, newLng, timestamp);
      return true;
    }

    final elapsedSeconds = timestamp.difference(_lastTimestamp!).inSeconds;
    final requiredInterval = isActiveDelivery ? activeDeliveryIntervalSeconds : idleIntervalSeconds;

    // 2. If minimum time interval has not elapsed, throttle/drop
    if (elapsedSeconds < requiredInterval) {
      return false;
    }

    // 3. Calculate distance delta using Haversine formula
    final distanceMeters = _haversineDistanceMeters(
      lat1: _lastLat!,
      lon1: _lastLng!,
      lat2: newLat,
      lon2: newLng,
    );

    // 4. If rider is stationary (movement < minDistanceMeters), skip update unless max idle time (e.g. 60s) reached
    if (distanceMeters < minDistanceMeters && elapsedSeconds < (requiredInterval * 3)) {
      return false;
    }

    // 5. Emit and update state
    _record(newLat, newLng, timestamp);
    return true;
  }

  void _record(double lat, double lng, DateTime timestamp) {
    _lastLat = lat;
    _lastLng = lng;
    _lastTimestamp = timestamp;
  }

  /// Calculates geodesic distance between two points on earth in meters
  static double _haversineDistanceMeters({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  static double _degreesToRadians(double degrees) => degrees * pi / 180.0;

  /// Resets throttler state
  void reset() {
    _lastLat = null;
    _lastLng = null;
    _lastTimestamp = null;
  }
}
