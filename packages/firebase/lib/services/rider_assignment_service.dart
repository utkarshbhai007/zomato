import 'dart:math';
import 'package:core/core.dart';
import 'package:models/models.dart';
import '../repositories/rider_repository.dart';
import '../repositories/notification_repository.dart';

/// Status of a dispatch offer sent to a rider candidate
enum DispatchOfferStatus {
  pending,
  accepted,
  rejected,
  expired;

  String toValue() => name;
}

/// Ranked candidate for rider assignment
class RiderCandidate {
  final String riderId;
  final String name;
  final String phone;
  final double lat;
  final double lng;
  final double distanceKm;
  final double rating;
  final int todayTrips;
  final DateTime lastHeartbeat;
  final double compositeScore;

  const RiderCandidate({
    required this.riderId,
    required this.name,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    required this.rating,
    required this.todayTrips,
    required this.lastHeartbeat,
    required this.compositeScore,
  });

  Map<String, dynamic> toMap() => {
        'riderId': riderId,
        'name': name,
        'phone': phone,
        'lat': lat,
        'lng': lng,
        'distanceKm': distanceKm,
        'rating': rating,
        'todayTrips': todayTrips,
        'lastHeartbeat': lastHeartbeat.toIso8601String(),
        'compositeScore': compositeScore,
      };
}

/// Dispatch offer representing an assignment request
class DispatchOffer {
  final String offerId;
  final String orderId;
  final String riderId;
  final DateTime expiresAt;
  final DispatchOfferStatus status;
  final int attemptIndex;
  final String? rejectionReason;

  const DispatchOffer({
    required this.offerId,
    required this.orderId,
    required this.riderId,
    required this.expiresAt,
    required this.status,
    this.attemptIndex = 1,
    this.rejectionReason,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  DispatchOffer copyWith({
    DispatchOfferStatus? status,
    String? rejectionReason,
  }) {
    return DispatchOffer(
      offerId: offerId,
      orderId: orderId,
      riderId: riderId,
      expiresAt: expiresAt,
      status: status ?? this.status,
      attemptIndex: attemptIndex,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}

/// Result of a dispatch operation
class DispatchResult {
  final bool isAssigned;
  final String orderId;
  final String? assignedRiderId;
  final DispatchOffer? activeOffer;
  final String? message;
  final bool isExhausted;

  const DispatchResult({
    required this.isAssigned,
    required this.orderId,
    this.assignedRiderId,
    this.activeOffer,
    this.message,
    this.isExhausted = false,
  });
}

/// Abstract Rider Assignment Service Interface
abstract class RiderAssignmentService {
  Future<Result<List<RiderCandidate>, AppException>> findAndRankEligibleRiders({
    required double pickupLat,
    required double pickupLng,
    double maxRadiusKm = 7.0,
    Duration maxLocationAge = const Duration(minutes: 10),
  });

  Future<Result<DispatchOffer, AppException>> dispatchOfferToBestCandidate({
    required String orderId,
    required double pickupLat,
    required double pickupLng,
    int timeoutSeconds = 45,
  });

  Future<Result<DispatchResult, AppException>> respondToOffer({
    required String offerId,
    required bool accept,
    String? rejectionReason,
  });

  Future<Result<DispatchResult, AppException>> handleOfferTimeout(String offerId);
}

/// Robust Mock implementation for development and testing
class MockRiderAssignmentService implements RiderAssignmentService {
  final RiderRepository riderRepo;
  final NotificationRepository notificationRepo;

  final Map<String, DispatchOffer> _activeOffers = {};
  final Map<String, List<RiderCandidate>> _candidateQueues = {};
  final Map<String, String> _riderActiveJobLocks = {};

  MockRiderAssignmentService({
    RiderRepository? riderRepo,
    NotificationRepository? notificationRepo,
  })  : riderRepo = riderRepo ?? MockRiderRepository(),
        notificationRepo = notificationRepo ?? MockNotificationRepository();

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * (pi / 180.0);
    final dLon = (lon2 - lon1) * (pi / 180.0);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * (pi / 180.0)) * cos(lat2 * (pi / 180.0)) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  @override
  Future<Result<List<RiderCandidate>, AppException>> findAndRankEligibleRiders({
    required double pickupLat,
    required double pickupLng,
    double maxRadiusKm = 7.0,
    Duration maxLocationAge = const Duration(minutes: 10),
  }) async {
    // Simulated pool of fleet couriers with varying status, distances, and heartbeats
    final now = DateTime.now();
    final candidateData = [
      {
        'id': 'rider_1',
        'name': 'Rahul Verma',
        'phone': '+919876543220',
        'status': RiderStatus.approved,
        'isOnline': true,
        'lat': pickupLat + 0.012, // ~1.3 km
        'lng': pickupLng + 0.008,
        'rating': 4.9,
        'todayTrips': 4,
        'heartbeat': now.subtract(const Duration(minutes: 1)),
      },
      {
        'id': 'rider_2',
        'name': 'Amit Kumar',
        'phone': '+919876543221',
        'status': RiderStatus.approved,
        'isOnline': true,
        'lat': pickupLat + 0.025, // ~2.8 km
        'lng': pickupLng + 0.015,
        'rating': 4.8,
        'todayTrips': 2,
        'heartbeat': now.subtract(const Duration(minutes: 3)),
      },
      {
        'id': 'rider_3',
        'name': 'Suresh Patel',
        'phone': '+919876543222',
        'status': RiderStatus.approved,
        'isOnline': true,
        'lat': pickupLat + 0.045, // ~5.1 km
        'lng': pickupLng + 0.030,
        'rating': 4.7,
        'todayTrips': 8,
        'heartbeat': now.subtract(const Duration(minutes: 5)),
      },
      {
        'id': 'rider_stale_location',
        'name': 'Vikram Singh',
        'phone': '+919876543223',
        'status': RiderStatus.approved,
        'isOnline': true,
        'lat': pickupLat + 0.010,
        'lng': pickupLng + 0.010,
        'rating': 4.9,
        'todayTrips': 1,
        'heartbeat': now.subtract(const Duration(minutes: 25)), // Stale heartbeat > 10m
      },
      {
        'id': 'rider_offline',
        'name': 'Deepak Joshi',
        'phone': '+919876543224',
        'status': RiderStatus.approved,
        'isOnline': false, // Offline
        'lat': pickupLat + 0.005,
        'lng': pickupLng + 0.005,
        'rating': 5.0,
        'todayTrips': 0,
        'heartbeat': now,
      },
      {
        'id': 'rider_out_of_radius',
        'name': 'Karan Mehta',
        'phone': '+919876543225',
        'status': RiderStatus.approved,
        'isOnline': true,
        'lat': pickupLat + 0.150, // ~16.8 km
        'lng': pickupLng + 0.100,
        'rating': 5.0,
        'todayTrips': 1,
        'heartbeat': now,
      },
    ];

    final candidates = <RiderCandidate>[];

    for (final r in candidateData) {
      // 1. Filter: Approved + Online
      if (r['status'] != RiderStatus.approved || r['isOnline'] != true) continue;

      final id = r['id'] as String;
      // 2. Filter: Single active job concurrency check
      if (_riderActiveJobLocks.containsKey(id)) continue;

      // 3. Filter: Location freshness
      final heartbeat = r['heartbeat'] as DateTime;
      if (now.difference(heartbeat) > maxLocationAge) continue;

      final lat = r['lat'] as double;
      final lng = r['lng'] as double;
      final distKm = _haversineKm(lat, lng, pickupLat, pickupLng);

      // 4. Filter: Service area radius
      if (distKm > maxRadiusKm) continue;

      // 5. Multi-Factor Scoring (60% Distance, 20% Rating, 20% Fairness)
      final rating = r['rating'] as double;
      final todayTrips = r['todayTrips'] as int;

      final distScore = 1.0 / (1.0 + distKm);
      final ratingScore = rating / 5.0;
      final fairnessScore = 1.0 / (1.0 + todayTrips);

      final compositeScore = 0.6 * distScore + 0.2 * ratingScore + 0.2 * fairnessScore;

      candidates.add(RiderCandidate(
        riderId: id,
        name: r['name'] as String,
        phone: r['phone'] as String,
        lat: lat,
        lng: lng,
        distanceKm: double.parse(distKm.toStringAsFixed(2)),
        rating: rating,
        todayTrips: todayTrips,
        lastHeartbeat: heartbeat,
        compositeScore: double.parse(compositeScore.toStringAsFixed(4)),
      ));
    }

    // Sort by composite ranking descending
    candidates.sort((a, b) => b.compositeScore.compareTo(a.compositeScore));

    return Success(candidates);
  }

  final List<NotificationModel> _sentNotifications = [];

  List<NotificationModel> get sentNotifications => List.unmodifiable(_sentNotifications);

  Future<void> _recordNotification({
    required String recipientId,
    required String title,
    required String body,
    required NotificationEventType eventType,
  }) async {
    final notif = NotificationModel(
      id: 'notif_disp_${DateTime.now().millisecondsSinceEpoch}_${_sentNotifications.length + 1}',
      userId: recipientId,
      recipientRole: recipientId == 'admin_ops' ? UserRole.admin : UserRole.rider,
      title: title,
      body: body,
      eventType: eventType,
      channel: NotificationChannel.both,
      type: 'dispatch',
      isRead: false,
      timestamp: DateTime.now(),
    );
    _sentNotifications.add(notif);
  }

  @override
  Future<Result<DispatchOffer, AppException>> dispatchOfferToBestCandidate({
    required String orderId,
    required double pickupLat,
    required double pickupLng,
    int timeoutSeconds = 45,
  }) async {
    final candidatesRes = await findAndRankEligibleRiders(pickupLat: pickupLat, pickupLng: pickupLng);
    if (candidatesRes.isFailure) {
      return Failure(candidatesRes.failureOrNull!);
    }

    final candidates = candidatesRes.successOrNull!;
    if (candidates.isEmpty) {
      // Escalation when no candidate exists
      await _recordNotification(
        recipientId: 'admin_ops',
        title: 'Dispatch Exhaustion Alert',
        body: 'No eligible riders available for Order #$orderId. Manual intervention required.',
        eventType: NotificationEventType.cancellationRefund,
      );
      return const Failure(NotFoundException('No eligible riders available in service area.'));
    }

    _candidateQueues[orderId] = List.of(candidates);

    final bestCandidate = candidates.first;
    final offerId = 'offer_${DateTime.now().millisecondsSinceEpoch}_1';
    final offer = DispatchOffer(
      offerId: offerId,
      orderId: orderId,
      riderId: bestCandidate.riderId,
      expiresAt: DateTime.now().add(Duration(seconds: timeoutSeconds)),
      status: DispatchOfferStatus.pending,
      attemptIndex: 1,
    );

    _activeOffers[offerId] = offer;

    // Send push / in-app notification to candidate
    await _recordNotification(
      recipientId: bestCandidate.riderId,
      title: 'New Delivery Job Request',
      body: 'Pickup at restaurant (${bestCandidate.distanceKm} km away). Accept within $timeoutSeconds seconds.',
      eventType: NotificationEventType.newDeliveryJob,
    );

    return Success(offer);
  }

  @override
  Future<Result<DispatchResult, AppException>> respondToOffer({
    required String offerId,
    required bool accept,
    String? rejectionReason,
  }) async {
    final offer = _activeOffers[offerId];
    if (offer == null) {
      return const Failure(NotFoundException('Dispatch offer not found.'));
    }

    if (offer.isExpired) {
      return handleOfferTimeout(offerId);
    }

    if (accept) {
      // Single-job concurrency check
      if (_riderActiveJobLocks.containsKey(offer.riderId)) {
        return const Failure(ValidationException('Rider already has an active conflicting job.'));
      }

      final acceptedOffer = offer.copyWith(status: DispatchOfferStatus.accepted);
      _activeOffers[offerId] = acceptedOffer;
      _riderActiveJobLocks[offer.riderId] = offer.orderId;

      return Success(DispatchResult(
        isAssigned: true,
        orderId: offer.orderId,
        assignedRiderId: offer.riderId,
        activeOffer: acceptedOffer,
        message: 'Rider successfully assigned.',
      ));
    } else {
      // Rejected -> Cascade to next candidate
      _activeOffers[offerId] = offer.copyWith(
        status: DispatchOfferStatus.rejected,
        rejectionReason: rejectionReason ?? 'Rider declined job',
      );

      return _cascadeToNextCandidate(offer.orderId, currentAttemptIndex: offer.attemptIndex);
    }
  }

  @override
  Future<Result<DispatchResult, AppException>> handleOfferTimeout(String offerId) async {
    final offer = _activeOffers[offerId];
    if (offer == null) {
      return const Failure(NotFoundException('Dispatch offer not found.'));
    }

    _activeOffers[offerId] = offer.copyWith(
      status: DispatchOfferStatus.expired,
      rejectionReason: '45s acceptance timeout expired',
    );

    return _cascadeToNextCandidate(offer.orderId, currentAttemptIndex: offer.attemptIndex);
  }

  Future<Result<DispatchResult, AppException>> _cascadeToNextCandidate(
    String orderId, {
    required int currentAttemptIndex,
  }) async {
    final queue = _candidateQueues[orderId] ?? [];
    final nextIndex = currentAttemptIndex;

    if (nextIndex < queue.length) {
      final nextCandidate = queue[nextIndex];
      final newOfferId = 'offer_${DateTime.now().millisecondsSinceEpoch}_${nextIndex + 1}';
      final newOffer = DispatchOffer(
        offerId: newOfferId,
        orderId: orderId,
        riderId: nextCandidate.riderId,
        expiresAt: DateTime.now().add(const Duration(seconds: 45)),
        status: DispatchOfferStatus.pending,
        attemptIndex: nextIndex + 1,
      );

      _activeOffers[newOfferId] = newOffer;

      await _recordNotification(
        recipientId: nextCandidate.riderId,
        title: 'New Delivery Job Request',
        body: 'Pickup at restaurant (${nextCandidate.distanceKm} km away). Accept within 45 seconds.',
        eventType: NotificationEventType.newDeliveryJob,
      );

      return Success(DispatchResult(
        isAssigned: false,
        orderId: orderId,
        activeOffer: newOffer,
        message: 'Cascaded to next eligible candidate: ${nextCandidate.name}',
      ));
    } else {
      // Entire candidate pool exhausted -> Notify Restaurant & Admin
      await _recordNotification(
        recipientId: 'admin_ops',
        title: 'Dispatch Exhaustion Alert',
        body: 'All eligible riders rejected/timed out for Order #$orderId. Auto-retry scheduled.',
        eventType: NotificationEventType.cancellationRefund,
      );

      return Success(DispatchResult(
        isAssigned: false,
        orderId: orderId,
        isExhausted: true,
        message: 'All eligible rider candidates exhausted. Escalated to admin ops.',
      ));
    }
  }
}
