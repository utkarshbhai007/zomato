import 'package:core/core.dart';
import 'package:models/models.dart';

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

  Future<Result<List<ReviewModel>, AppException>> getRestaurantReviews(String restaurantId);
  Future<Result<List<ReviewModel>, AppException>> getRiderReviews(String riderId);
}

class MockReviewRepository implements ReviewRepository {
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
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  };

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
      createdAt: DateTime.now(),
    );

    _restaurantReviews.putIfAbsent(restaurantId, () => []).add(newReview);
    return Success(newReview);
  }

  @override
  Future<Result<List<ReviewModel>, AppException>> getRestaurantReviews(String restaurantId) async {
    return Success(_restaurantReviews[restaurantId] ?? []);
  }

  @override
  Future<Result<List<ReviewModel>, AppException>> getRiderReviews(String riderId) async {
    final allReviews = _restaurantReviews.values.expand((element) => element).toList();
    final riderReviews = allReviews.where((r) => r.riderId == riderId).toList();
    return Success(riderReviews);
  }
}
