import 'package:core/core.dart';
import 'package:models/models.dart';
import 'order_repository.dart';
import '../services/security_policy_service.dart';

abstract class ReviewRepository {
  Future<Result<ReviewModel, AppException>> submitReview({
    required String orderId,
    required String restaurantId,
    String? riderId,
    required String userId,
    required String userName,
    required double restaurantRating,
    double? riderRating,
    required String comment,
  });

  Future<Result<ReviewModel, AppException>> moderateReview({
    required String reviewId,
    required String action, // 'approved', 'flagged', 'hidden', 'rejected'
    String? moderationNotes,
    required String adminId,
  });

  Future<Result<List<ReviewModel>, AppException>> getRestaurantReviews(String restaurantId);
  Future<Result<List<ReviewModel>, AppException>> getRiderReviews(String riderId);
  Future<Result<double, AppException>> getRestaurantAggregateRating(String restaurantId);
  Future<Result<double, AppException>> getRiderAggregateRating(String riderId);
}

class MockReviewRepository implements ReviewRepository {
  final OrderRepository orderRepo;
  final SecurityPolicyService securityPolicyService;

  final Map<String, List<ReviewModel>> _restaurantReviews = {
    'rest_1': [
      ReviewModel(
        id: 'rev_1',
        orderId: 'ORD_9001',
        restaurantId: 'rest_1',
        riderId: 'rider_me',
        userId: 'user_1',
        userName: 'Aakash Verma',
        restaurantRating: 5.0,
        riderRating: 5.0,
        comment: 'Delicious hot biryani and super fast delivery!',
        moderationStatus: 'approved',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  };

  MockReviewRepository({
    OrderRepository? orderRepo,
    SecurityPolicyService? securityPolicyService,
  })  : orderRepo = orderRepo ?? MockOrderRepository(),
        securityPolicyService = securityPolicyService ?? SecurityPolicyService();

  @override
  Future<Result<ReviewModel, AppException>> submitReview({
    required String orderId,
    required String restaurantId,
    String? riderId,
    required String userId,
    required String userName,
    required double restaurantRating,
    double? riderRating,
    required String comment,
  }) async {
    if (restaurantRating < 1.0 || restaurantRating > 5.0) {
      return const Failure(ValidationException('Restaurant rating must be between 1.0 and 5.0.'));
    }
    if (riderRating != null && (riderRating < 1.0 || riderRating > 5.0)) {
      return const Failure(ValidationException('Rider rating must be between 1.0 and 5.0.'));
    }

    // 1. Validate Order eligibility: Must be delivered or closed
    final orderRes = await orderRepo.getOrderById(orderId);
    if (orderRes.isFailure) {
      return Failure(orderRes.failureOrNull!);
    }

    final order = orderRes.successOrNull!;
    if (order.status != OrderStatus.delivered && order.status != OrderStatus.closed) {
      return const Failure(ValidationException('Only completed/delivered orders may be reviewed.'));
    }

    final reviews = _restaurantReviews.putIfAbsent(restaurantId, () => []);

    // 2. Single review constraint per order component: update if exists
    final existingIndex = reviews.indexWhere((r) => r.orderId == orderId && r.userId == userId);
    if (existingIndex != -1) {
      final existing = reviews[existingIndex];
      final updated = existing.copyWith(
        restaurantRating: restaurantRating,
        riderRating: riderRating,
        comment: comment,
        moderationStatus: 'approved',
      );
      reviews[existingIndex] = updated;
      return Success(updated);
    }

    final newReview = ReviewModel(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      restaurantId: restaurantId,
      riderId: riderId,
      userId: userId,
      userName: userName,
      restaurantRating: restaurantRating,
      riderRating: riderRating,
      comment: comment,
      moderationStatus: 'approved',
      createdAt: DateTime.now(),
    );

    reviews.add(newReview);
    return Success(newReview);
  }

  @override
  Future<Result<ReviewModel, AppException>> moderateReview({
    required String reviewId,
    required String action,
    String? moderationNotes,
    required String adminId,
  }) async {
    for (final entry in _restaurantReviews.entries) {
      final reviews = entry.value;
      final idx = reviews.indexWhere((r) => r.id == reviewId);
      if (idx != -1) {
        final existing = reviews[idx];
        final updated = existing.copyWith(moderationStatus: action);
        reviews[idx] = updated;

        securityPolicyService.logPrivilegedAdminAction(
          actorId: adminId,
          actorRole: UserRole.admin,
          action: 'MODERATE_REVIEW_${action.toUpperCase()}',
          resourceType: 'review',
          resourceId: reviewId,
          afterState: {'moderationStatus': action, 'notes': moderationNotes},
        );

        return Success(updated);
      }
    }

    return const Failure(NotFoundException('Review not found.'));
  }

  @override
  Future<Result<List<ReviewModel>, AppException>> getRestaurantReviews(String restaurantId) async {
    final list = _restaurantReviews[restaurantId] ?? [];
    // Only approved reviews visible to customers
    final approved = list.where((r) => r.moderationStatus == 'approved').toList();
    return Success(approved);
  }

  @override
  Future<Result<List<ReviewModel>, AppException>> getRiderReviews(String riderId) async {
    final allReviews = _restaurantReviews.values.expand((element) => element).toList();
    // Only approved reviews visible
    final approved = allReviews.where((r) => r.riderId == riderId && r.moderationStatus == 'approved').toList();
    return Success(approved);
  }

  @override
  Future<Result<double, AppException>> getRestaurantAggregateRating(String restaurantId) async {
    final list = _restaurantReviews[restaurantId] ?? [];
    final approved = list.where((r) => r.moderationStatus == 'approved').toList();
    if (approved.isEmpty) return const Success(5.0);

    final total = approved.fold<double>(0.0, (sum, r) => sum + r.restaurantRating);
    final avg = double.parse((total / approved.length).toStringAsFixed(1));
    return Success(avg);
  }

  @override
  Future<Result<double, AppException>> getRiderAggregateRating(String riderId) async {
    final allReviews = _restaurantReviews.values.expand((element) => element).toList();
    final approved = allReviews.where((r) => r.riderId == riderId && r.riderRating != null && r.moderationStatus == 'approved').toList();
    if (approved.isEmpty) return const Success(5.0);

    final total = approved.fold<double>(0.0, (sum, r) => sum + r.riderRating!);
    final avg = double.parse((total / approved.length).toStringAsFixed(1));
    return Success(avg);
  }
}
