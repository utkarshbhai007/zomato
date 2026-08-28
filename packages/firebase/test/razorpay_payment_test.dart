import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 20: Payments — Razorpay Engine Tests', () {
    late RazorpayPaymentService razorpayService;
    late SecurityPolicyService securityPolicyService;

    setUp(() {
      securityPolicyService = SecurityPolicyService();
      razorpayService = MockRazorpayPaymentService(securityPolicyService: securityPolicyService);
    });

    test('1. Business Account & Authoritative Amount: Creates server-side payment order', () async {
      final res = await razorpayService.createPaymentOrder(
        orderId: 'ORD_9912',
        amountMinor: 48500, // ₹485.00
      );

      expect(res.isSuccess, isTrue);
      final data = res.successOrNull!;
      expect(data['keyId'], equals('rzp_test_51MockAccountKey99'));
      expect(data['amountMinor'], equals(48500));
      expect(data['currency'], equals('INR'));
      expect(data['razorpayOrderId'], startsWith('rzp_order_'));
    });

    test('2. Amount Validation: Rejects zero or negative amounts', () async {
      final res = await razorpayService.createPaymentOrder(
        orderId: 'ORD_9912',
        amountMinor: 0,
      );
      expect(res.isFailure, isTrue);
    });

    test('3. Idempotency Key: Deduplicates payment attempts and returns existing order', () async {
      const idempotencyKey = 'idem_key_unique_12345';

      // First attempt
      final attempt1 = await razorpayService.createPaymentOrder(
        orderId: 'ORD_9912',
        amountMinor: 35000,
        idempotencyKey: idempotencyKey,
      );
      expect(attempt1.isSuccess, isTrue);
      final rzpOrderId1 = attempt1.successOrNull!['razorpayOrderId'];

      // Second attempt with identical key -> must return same order ID
      final attempt2 = await razorpayService.createPaymentOrder(
        orderId: 'ORD_9912',
        amountMinor: 35000,
        idempotencyKey: idempotencyKey,
      );
      expect(attempt2.isSuccess, isTrue);
      final rzpOrderId2 = attempt2.successOrNull!['razorpayOrderId'];

      expect(rzpOrderId1, equals(rzpOrderId2));
    });

    test('4. Signature Verification: Valid signature successfully marks payment paid', () async {
      final res = await razorpayService.verifyPaymentSignature(
        orderId: 'ORD_9912',
        razorpayOrderId: 'rzp_order_9912',
        razorpayPaymentId: 'pay_9912_valid',
        razorpaySignature: 'sig_valid_sha256_hash',
      );

      expect(res.isSuccess, isTrue);
      final data = res.successOrNull!;
      expect(data['verified'], isTrue);
      expect(data['paymentStatus'], equals('paid'));
      expect(data['providerPaymentId'], equals('pay_9912_valid'));
    });

    test('5. Security Defense: Rejects forged or empty signatures', () async {
      final forgedRes = await razorpayService.verifyPaymentSignature(
        orderId: 'ORD_9912',
        razorpayOrderId: 'rzp_order_9912',
        razorpayPaymentId: 'pay_9912_hacked',
        razorpaySignature: 'forged_fake_sig',
      );
      expect(forgedRes.isFailure, isTrue);

      final emptyRes = await razorpayService.verifyPaymentSignature(
        orderId: 'ORD_9912',
        razorpayOrderId: 'rzp_order_9912',
        razorpayPaymentId: 'pay_9912_hacked',
        razorpaySignature: '',
      );
      expect(emptyRes.isFailure, isTrue);
    });

    test('6. Webhook: Handles payment.captured event authoritatively', () async {
      final res = await razorpayService.handleWebhookEvent(
        event: 'payment.captured',
        payload: {
          'payment': {
            'entity': {
              'id': 'pay_webhook_capt_123',
              'notes': {'orderId': 'ORD_9912'},
            },
          },
        },
      );
      expect(res.isSuccess, isTrue);
      expect(res.successOrNull!['status'], equals('captured'));
    });

    test('7. Webhook: Handles payment.failed event with bank decline reason', () async {
      final res = await razorpayService.handleWebhookEvent(
        event: 'payment.failed',
        payload: {
          'payment': {
            'entity': {
              'id': 'pay_webhook_fail_123',
              'error_description': 'Insufficient balance in bank account',
              'notes': {'orderId': 'ORD_9912'},
            },
          },
        },
      );
      expect(res.isSuccess, isTrue);
      expect(res.successOrNull!['status'], equals('failed'));
    });

    test('8. Webhook: Handles payment.disputed and refund.processed events', () async {
      final disputeRes = await razorpayService.handleWebhookEvent(
        event: 'payment.disputed',
        payload: {
          'dispute': {
            'entity': {
              'id': 'disp_123',
              'payment_id': 'pay_123',
            },
          },
        },
      );
      expect(disputeRes.isSuccess, isTrue);
      expect(disputeRes.successOrNull!['status'], equals('disputed'));

      final refundRes = await razorpayService.handleWebhookEvent(
        event: 'refund.processed',
        payload: {
          'refund': {
            'entity': {
              'id': 'rfnd_123',
              'payment_id': 'pay_123',
            },
          },
        },
      );
      expect(refundRes.isSuccess, isTrue);
      expect(refundRes.successOrNull!['status'], equals('refunded'));
    });

    test('9. Privileged Admin Refund: Initiates refund and updates state', () async {
      final res = await razorpayService.initiateAdminRefund(
        orderId: 'ORD_9912',
        amountMinor: 35000,
        reason: 'Customer complaint: delayed delivery and cold food',
        adminId: 'admin_super_01',
      );

      expect(res.isSuccess, isTrue);
      final data = res.successOrNull!;
      expect(data['refundId'], startsWith('rfnd_'));
      expect(data['refundAmountMinor'], equals(35000));
      expect(data['status'], equals('refunded'));
    });

    test('10. Audit Logging: Privileged refund creates immutable audit trail', () async {
      await razorpayService.initiateAdminRefund(
        orderId: 'ORD_AUDIT_99',
        amountMinor: 50000,
        reason: 'Customer cancellation within policy window',
        adminId: 'admin_audit_01',
      );

      final logs = securityPolicyService.auditLogs;
      expect(logs.any((l) => l.action == 'INITIATE_RAZORPAY_REFUND' && l.resourceId == 'ORD_AUDIT_99'), isTrue);
    });
  });
}
