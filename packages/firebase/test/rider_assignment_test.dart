import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 22: Rider Assignment & Dispatch Engine Tests', () {
    late RiderAssignmentService assignmentService;
    late NotificationRepository notificationRepo;

    const double pickupLat = 12.9716;
    const double pickupLng = 77.5946;

    setUp(() {
      notificationRepo = MockNotificationRepository();
      assignmentService = MockRiderAssignmentService(notificationRepo: notificationRepo);
    });

    test('1. Eligibility & Filtering: Filters approved, online, fresh, and within-radius riders', () async {
      final res = await assignmentService.findAndRankEligibleRiders(
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        maxRadiusKm: 7.0,
      );

      expect(res.isSuccess, isTrue);
      final candidates = res.successOrNull!;
      expect(candidates, isNotEmpty);

      // Verify excluded couriers
      expect(candidates.any((c) => c.riderId == 'rider_offline'), isFalse);
      expect(candidates.any((c) => c.riderId == 'rider_stale_location'), isFalse);
      expect(candidates.any((c) => c.riderId == 'rider_out_of_radius'), isFalse);
    });

    test('2. Multi-Factor Ranking: Ranks by distance, rating, and workload fairness', () async {
      final res = await assignmentService.findAndRankEligibleRiders(
        pickupLat: pickupLat,
        pickupLng: pickupLng,
      );

      expect(res.isSuccess, isTrue);
      final candidates = res.successOrNull!;
      expect(candidates.length, greaterThanOrEqualTo(2));

      // Closer candidate with high rating should rank first
      final topCandidate = candidates.first;
      expect(topCandidate.riderId, equals('rider_1'));
      expect(topCandidate.distanceKm, lessThan(candidates[1].distanceKm));
      expect(topCandidate.compositeScore, greaterThanOrEqualTo(candidates[1].compositeScore));
    });

    test('3. Dispatch Offer: Sends delivery request to top candidate with 45s timeout', () async {
      final res = await assignmentService.dispatchOfferToBestCandidate(
        orderId: 'ORD_DISPATCH_101',
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        timeoutSeconds: 45,
      );

      expect(res.isSuccess, isTrue);
      final offer = res.successOrNull!;
      expect(offer.orderId, equals('ORD_DISPATCH_101'));
      expect(offer.riderId, equals('rider_1'));
      expect(offer.status, equals(DispatchOfferStatus.pending));
      expect(offer.isExpired, isFalse);
    });

    test('4. Acceptance Flow: Candidate accepts offer and gets assigned', () async {
      final offerRes = await assignmentService.dispatchOfferToBestCandidate(
        orderId: 'ORD_DISPATCH_102',
        pickupLat: pickupLat,
        pickupLng: pickupLng,
      );
      final offer = offerRes.successOrNull!;

      final respondRes = await assignmentService.respondToOffer(
        offerId: offer.offerId,
        accept: true,
      );

      expect(respondRes.isSuccess, isTrue);
      final dispatchResult = respondRes.successOrNull!;
      expect(dispatchResult.isAssigned, isTrue);
      expect(dispatchResult.assignedRiderId, equals('rider_1'));
      expect(dispatchResult.activeOffer?.status, equals(DispatchOfferStatus.accepted));
    });

    test('5. Rejection & Cascading: Rejection automatically cascades to next eligible candidate', () async {
      final offerRes = await assignmentService.dispatchOfferToBestCandidate(
        orderId: 'ORD_DISPATCH_103',
        pickupLat: pickupLat,
        pickupLng: pickupLng,
      );
      final offer = offerRes.successOrNull!;

      // Rider 1 declines
      final respondRes = await assignmentService.respondToOffer(
        offerId: offer.offerId,
        accept: false,
        rejectionReason: 'Vehicle maintenance',
      );

      expect(respondRes.isSuccess, isTrue);
      final dispatchResult = respondRes.successOrNull!;
      expect(dispatchResult.isAssigned, isFalse);
      expect(dispatchResult.activeOffer, isNotNull);
      expect(dispatchResult.activeOffer?.riderId, equals('rider_2'));
      expect(dispatchResult.activeOffer?.attemptIndex, equals(2));
    });

    test('6. Timeout Expiry & Cascading: 45s expiration automatically cascades to next candidate', () async {
      final offerRes = await assignmentService.dispatchOfferToBestCandidate(
        orderId: 'ORD_DISPATCH_104',
        pickupLat: pickupLat,
        pickupLng: pickupLng,
      );
      final offer = offerRes.successOrNull!;

      // Timeout expires
      final timeoutRes = await assignmentService.handleOfferTimeout(offer.offerId);
      expect(timeoutRes.isSuccess, isTrue);
      final dispatchResult = timeoutRes.successOrNull!;
      expect(dispatchResult.isAssigned, isFalse);
      expect(dispatchResult.activeOffer?.riderId, equals('rider_2'));
    });

    test('7. Exhaustion & Escalation: Alerts admin when all eligible candidates decline', () async {
      final offerRes = await assignmentService.dispatchOfferToBestCandidate(
        orderId: 'ORD_DISPATCH_105',
        pickupLat: pickupLat,
        pickupLng: pickupLng,
      );
      var currentOffer = offerRes.successOrNull!;

      // Reject all candidates in queue (rider 1, rider 2, rider 3)
      for (int i = 0; i < 3; i++) {
        final res = await assignmentService.respondToOffer(
          offerId: currentOffer.offerId,
          accept: false,
          rejectionReason: 'Too busy',
        );
        if (res.successOrNull?.activeOffer != null) {
          currentOffer = res.successOrNull!.activeOffer!;
        } else {
          // Exhausted
          expect(res.successOrNull?.isExhausted, isTrue);
        }
      }

      final mockService = assignmentService as MockRiderAssignmentService;
      expect(mockService.sentNotifications.any((n) => n.title.contains('Exhaustion Alert')), isTrue);
    });

    test('8. Concurrency Lock: Prevents conflicting double assignments for active courier', () async {
      // Rider 1 accepts order 1
      final offer1 = await assignmentService.dispatchOfferToBestCandidate(
        orderId: 'ORD_LOCK_1',
        pickupLat: pickupLat,
        pickupLng: pickupLng,
      );
      await assignmentService.respondToOffer(offerId: offer1.successOrNull!.offerId, accept: true);

      // Query eligible riders for second order -> Rider 1 must be locked/excluded
      final secondRun = await assignmentService.findAndRankEligibleRiders(
        pickupLat: pickupLat,
        pickupLng: pickupLng,
      );
      expect(secondRun.successOrNull!.any((c) => c.riderId == 'rider_1'), isFalse);
    });
  });
}
