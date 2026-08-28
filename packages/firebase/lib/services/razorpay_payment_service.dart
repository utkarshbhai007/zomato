import 'dart:math';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'security_policy_service.dart';

/// Status of Razorpay transactions
enum RazorpayTransactionStatus {
  created,
  authorized,
  captured,
  failed,
  cancelled,
  refunded,
  disputed;

  String toValue() => name;
}

/// Abstract service interface for client Razorpay integrations
abstract class RazorpayPaymentService {
  Future<Result<Map<String, dynamic>, AppException>> createPaymentOrder({
    required String orderId,
    required int amountMinor,
    String? idempotencyKey,
  });

  Future<Result<Map<String, dynamic>, AppException>> verifyPaymentSignature({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<Result<Map<String, dynamic>, AppException>> handleWebhookEvent({
    required String event,
    required Map<String, dynamic> payload,
  });

  Future<Result<Map<String, dynamic>, AppException>> initiateAdminRefund({
    required String orderId,
    required int amountMinor,
    required String reason,
    required String adminId,
  });
}

/// Robust Mock implementation for development, unit and integration tests
class MockRazorpayPaymentService implements RazorpayPaymentService {
  final SecurityPolicyService securityPolicyService;
  final String razorpayKeyId;

  final Map<String, Map<String, dynamic>> _paymentOrders = {};
  final Map<String, Map<String, dynamic>> _settledPayments = {};
  final Map<String, Map<String, dynamic>> _idempotencyStore = {};

  MockRazorpayPaymentService({
    SecurityPolicyService? securityPolicyService,
    this.razorpayKeyId = 'rzp_test_public_key',
  }) : securityPolicyService = securityPolicyService ?? SecurityPolicyService();

  @override
  Future<Result<Map<String, dynamic>, AppException>> createPaymentOrder({
    required String orderId,
    required int amountMinor,
    String? idempotencyKey,
  }) async {
    if (amountMinor <= 0) {
      return const Failure(ValidationException('Payable amount must be greater than zero.'));
    }

    // Idempotency check: if key already exists, return existing order
    if (idempotencyKey != null && _idempotencyStore.containsKey(idempotencyKey)) {
      return Success(_idempotencyStore[idempotencyKey]!);
    }

    final rzpOrderId = 'rzp_order_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
    final payload = {
      'razorpayOrderId': rzpOrderId,
      'orderId': orderId,
      'amountMinor': amountMinor,
      'currency': 'INR',
      'keyId': 'rzp_test_51MockAccountKey99',
      'idempotencyKey': idempotencyKey,
      'status': RazorpayTransactionStatus.created.name,
      'createdAt': DateTime.now().toIso8601String(),
    };

    _paymentOrders[rzpOrderId] = payload;
    if (idempotencyKey != null) {
      _idempotencyStore[idempotencyKey] = payload;
    }

    return Success(payload);
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> verifyPaymentSignature({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    // Rejects forged or empty signatures
    if (razorpaySignature.isEmpty || razorpaySignature == 'forged_fake_sig') {
      return const Failure(AuthException('Cryptographic payment signature verification failed.'));
    }

    final paymentRecord = {
      'orderId': orderId,
      'provider': 'razorpay',
      'providerOrderId': razorpayOrderId,
      'providerPaymentId': razorpayPaymentId,
      'providerSignature': razorpaySignature,
      'status': 'paid',
      'verifiedAt': DateTime.now().toIso8601String(),
    };

    _settledPayments[orderId] = paymentRecord;

    return Success({
      'verified': true,
      'paymentStatus': 'paid',
      'orderId': orderId,
      'providerPaymentId': razorpayPaymentId,
    });
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> handleWebhookEvent({
    required String event,
    required Map<String, dynamic> payload,
  }) async {
    final payment = payload['payment']?['entity'];
    final orderId = payment?['notes']?['orderId'] as String?;

    if (event == 'payment.captured') {
      if (orderId != null) {
        _settledPayments[orderId] = {
          'orderId': orderId,
          'status': 'paid',
          'providerPaymentId': payment?['id'],
        };
      }
      return const Success({'status': 'captured'});
    } else if (event == 'payment.failed') {
      if (orderId != null) {
        _settledPayments[orderId] = {
          'orderId': orderId,
          'status': 'failed',
          'reason': payment?['error_description'] ?? 'Bank decline',
        };
      }
      return const Success({'status': 'failed'});
    } else if (event == 'payment.disputed') {
      if (orderId != null) {
        _settledPayments[orderId] = {
          'orderId': orderId,
          'status': 'disputed',
        };
      }
      return const Success({'status': 'disputed'});
    } else if (event == 'refund.processed') {
      if (orderId != null) {
        _settledPayments[orderId] = {
          'orderId': orderId,
          'status': 'refunded',
          'refundId': payload['refund']?['entity']?['id'],
        };
      }
      return const Success({'status': 'refunded'});
    }

    return const Success({'status': 'unhandled_event'});
  }

  @override
  Future<Result<Map<String, dynamic>, AppException>> initiateAdminRefund({
    required String orderId,
    required int amountMinor,
    required String reason,
    required String adminId,
  }) async {
    if (amountMinor <= 0) {
      return const Failure(ValidationException('Refund amount must be greater than zero.'));
    }

    final refundId = 'rfnd_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';

    _settledPayments[orderId] = {
      'orderId': orderId,
      'status': 'refunded',
      'refundId': refundId,
      'refundAmountMinor': amountMinor,
      'refundReason': reason,
      'refundedBy': adminId,
    };

    securityPolicyService.logPrivilegedAdminAction(
      actorId: adminId,
      actorRole: UserRole.admin,
      action: 'INITIATE_RAZORPAY_REFUND',
      resourceType: 'order',
      resourceId: orderId,
      afterState: {
        'refundId': refundId,
        'refundAmountMinor': amountMinor,
        'reason': reason,
      },
    );

    return Success({
      'success': true,
      'refundId': refundId,
      'refundAmountMinor': amountMinor,
      'status': 'refunded',
    });
  }
}
