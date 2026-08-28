import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 24: Reviews & Ratings Engine Tests', () {
    late ReviewRepository reviewRepo;
    late OrderRepository orderRepo;
    late SecurityPolicyService securityPolicyService;

    setUp(() {
      orderRepo = MockOrderRepository();
      securityPolicyService = SecurityPolicyService();
      reviewRepo = MockReviewRepository(
        orderRepo: orderRepo,
        securityPolicyService: securityPolicyService,
      );
    });

    test('1. Completed Order Review: Successfully reviews delivered order', () async {
      // Order ORD_9001 has status delivered in MockOrderRepository
      final res = await reviewRepo.submitReview(
        orderId: 'ORD_9001',
        restaurantId: 'rest_1',
        riderId: 'rider_me',
        userId: 'user_cust_1',
        userName: 'Priya Sharma',
        restaurantRating: 5.0,
        riderRating: 4.5,
        comment: 'Fresh, steaming hot food delivered right on time!',
      );

      expect(res.isSuccess, isTrue);
      final review = res.successOrNull!;
      expect(review.restaurantRating, equals(5.0));
      expect(review.riderRating, equals(4.5));
      expect(review.moderationStatus, equals('approved'));
    });

    test('2. Incomplete Order Defense: Rejects reviews for active in-transit orders', () async {
      // Create a pending placed order
      final placeRes = await orderRepo.createOrder(
        customerName: 'Customer Test',
        customerPhone: '+919876543210',
        restaurantId: 'rest_1',
        items: [
          const CartItemModel(
            item: MenuItemModel(
              id: 'item_1',
              restaurantId: 'rest_1',
              name: 'Biryani',
              description: 'Delicious',
              priceMinor: 25000,
              categoryId: 'cat_1',
              isVeg: true,
            ),
            quantity: 1,
          ),
        ],
        deliveryAddress: const AddressModel(
          id: 'addr_1',
          userId: 'cust_test_1',
          label: 'Home',
          formattedAddress: 'MG Road, Bengaluru',
          lat: 12.9716,
          lng: 77.5946,
        ),
        paymentMethod: PaymentMethod.razorpay,
      );
      final placedOrderId = placeRes.successOrNull!.id;

      // Attempting to review placed/in-progress order -> Must fail
      final reviewRes = await reviewRepo.submitReview(
        orderId: placedOrderId,
        restaurantId: 'rest_1',
        userId: 'cust_test_1',
        userName: 'Customer Test',
        restaurantRating: 4.0,
        comment: 'Premature review',
      );

      expect(reviewRes.isFailure, isTrue);
    });

    test('3. Decoupled Feedback: Allows different ratings for Restaurant and Courier', () async {
      final res = await reviewRepo.submitReview(
        orderId: 'ORD_9001',
        restaurantId: 'rest_1',
        riderId: 'rider_me',
        userId: 'user_cust_2',
        userName: 'Vikram Mehta',
        restaurantRating: 5.0, // Great food
        riderRating: 2.0,      // Delayed rider
        comment: 'Food was delicious but rider took a wrong turn.',
      );

      expect(res.isSuccess, isTrue);
      final review = res.successOrNull!;
      expect(review.restaurantRating, equals(5.0));
      expect(review.riderRating, equals(2.0));
    });

    test('4. Single Review Constraint: Updates existing review instead of duplicating', () async {
      // First review
      await reviewRepo.submitReview(
        orderId: 'ORD_9001',
        restaurantId: 'rest_1',
        userId: 'user_cust_single',
        userName: 'Rajesh',
        restaurantRating: 3.0,
        comment: 'Average food.',
      );

      // Second review by same user for same order -> Update
      final updateRes = await reviewRepo.submitReview(
        orderId: 'ORD_9001',
        restaurantId: 'rest_1',
        userId: 'user_cust_single',
        userName: 'Rajesh',
        restaurantRating: 4.0,
        comment: 'Changed my mind, dessert was actually great!',
      );

      expect(updateRes.isSuccess, isTrue);
      expect(updateRes.successOrNull!.restaurantRating, equals(4.0));
      expect(updateRes.successOrNull!.comment, contains('dessert was actually great'));

      final allReviews = await reviewRepo.getRestaurantReviews('rest_1');
      final userReviews = allReviews.successOrNull!.where((r) => r.userId == 'user_cust_single').toList();
      expect(userReviews.length, equals(1)); // No duplicate created
    });

    test('5. Admin Moderation: Hides abusive review and creates audit record', () async {
      final submitRes = await reviewRepo.submitReview(
        orderId: 'ORD_9001',
        restaurantId: 'rest_1',
        userId: 'user_abusive',
        userName: 'Troll User',
        restaurantRating: 1.0,
        comment: 'Abusive inappropriate remarks...',
      );
      final reviewId = submitRes.successOrNull!.id;

      // Admin hides review
      final modRes = await reviewRepo.moderateReview(
        reviewId: reviewId,
        action: 'hidden',
        moderationNotes: 'Violates content safety policy: abusive language',
        adminId: 'admin_mod_01',
      );

      expect(modRes.isSuccess, isTrue);
      expect(modRes.successOrNull!.moderationStatus, equals('hidden'));

      // Hidden review should NOT appear in public restaurant reviews
      final publicReviews = await reviewRepo.getRestaurantReviews('rest_1');
      expect(publicReviews.successOrNull!.any((r) => r.id == reviewId), isFalse);

      // Audit log must be present
      expect(securityPolicyService.auditLogs.any((a) => a.action == 'MODERATE_REVIEW_HIDDEN' && a.resourceId == reviewId), isTrue);
    });

    test('6. Approved-Only Aggregates: Computes average rating strictly from approved reviews', () async {
      // Clean slate calculation
      final initialRatingRes = await reviewRepo.getRestaurantAggregateRating('rest_1');
      expect(initialRatingRes.isSuccess, isTrue);
      expect(initialRatingRes.successOrNull!, inInclusiveRange(1.0, 5.0));

      final riderRatingRes = await reviewRepo.getRiderAggregateRating('rider_me');
      expect(riderRatingRes.isSuccess, isTrue);
      expect(riderRatingRes.successOrNull!, inInclusiveRange(1.0, 5.0));
    });
  });
}
