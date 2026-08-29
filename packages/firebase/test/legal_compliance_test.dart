import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 26: Legal, Policy & Compliance Tests', () {
    late ComplianceService complianceService;
    late SecurityPolicyService securityPolicyService;

    setUp(() {
      securityPolicyService = SecurityPolicyService();
      complianceService = MockComplianceService(
        securityPolicyService: securityPolicyService,
      );
    });

    test('1. Terms & Conditions: Authoritative terms text and acceptance logging', () async {
      expect(LegalPolicies.termsAndConditionsContent, contains('MARKETPLACE INTERMEDIARY'));
      expect(LegalPolicies.termsAndConditionsContent, contains('PRICING, COMMISSIONS & TAXES'));

      final consentRes = await complianceService.recordUserConsent(
        uid: 'user_cust_1',
        termsAccepted: true,
        privacyAccepted: true,
        ipAddress: '192.168.1.10',
      );

      expect(consentRes.isSuccess, isTrue);
      final record = consentRes.successOrNull!;
      expect(record.termsAccepted, isTrue);
      expect(record.privacyAccepted, isTrue);
      expect(record.termsVersion, equals(LegalPolicies.version));
    });

    test('2. Privacy Policy: DPDP Act compliance, geolocation and no raw CVV storage', () async {
      expect(LegalPolicies.privacyPolicyContent, contains('Digital Personal Data Protection (DPDP) Act'));
      expect(LegalPolicies.privacyPolicyContent, contains('GEOLOCATION TELEMATICS'));
      expect(LegalPolicies.privacyPolicyContent, contains('No raw CVVs or banking PINs are ever stored'));

      final consent = await complianceService.getConsentRecord('user_cust_1');
      expect(consent.isSuccess, isTrue);
    });

    test('3. Refund & Cancellation Policy: Defines cancellation tiers & settlement rules', () {
      expect(LegalPolicies.refundPolicyContent, contains('Free Cancellation: Within 60 seconds'));
      expect(LegalPolicies.refundPolicyContent, contains('50% deduction applies'));
      expect(LegalPolicies.refundPolicyContent, contains('100% deduction'));
      expect(LegalPolicies.refundPolicyContent, contains('PriBite Wallet: Instant'));
    });

    test('4. Restaurant Partner Terms: FSSAI hygiene, commercial commission & catalog SLAs', () {
      expect(LegalPolicies.restaurantPartnerTermsContent, contains('FSSAI Food License'));
      expect(LegalPolicies.restaurantPartnerTermsContent, contains('COMMERCIAL COMMISSIONS'));
      expect(LegalPolicies.restaurantPartnerTermsContent, contains('FOOD HYGIENE & PREPARATION SLA'));
    });

    test('5. Rider Partner Terms: Gig contractor status, safety gear & masked calls', () {
      expect(LegalPolicies.riderPartnerTermsContent, contains('INDEPENDENT CONTRACTOR STATUS'));
      expect(LegalPolicies.riderPartnerTermsContent, contains('SAFETY & COMPLIANCE'));
      expect(LegalPolicies.riderPartnerTermsContent, contains('TELEMATICS & MASKED CALLS'));
    });

    test('6. Cookie & Analytics Disclosure: Records granular user cookie preferences', () async {
      expect(LegalPolicies.cookiePolicyContent, contains('ESSENTIAL COOKIES'));
      expect(LegalPolicies.cookiePolicyContent, contains('ANALYTICS & PERFORMANCE'));

      final cookieRes = await complianceService.recordCookiePreference(
        sessionId: 'session_web_991',
        analyticsAllowed: true,
        marketingAllowed: false,
      );

      expect(cookieRes.isSuccess, isTrue);
    });

    test('7. Promotional Notification Consent: Toggles marketing opt-in channels', () async {
      // Opt-in to Push & WhatsApp marketing
      final optInRes = await complianceService.updatePromotionalConsent(
        uid: 'user_cust_1',
        promotionalOptIn: true,
        promotionalChannels: ['push', 'whatsapp'],
      );

      expect(optInRes.isSuccess, isTrue);
      expect(optInRes.successOrNull!.promotionalOptIn, isTrue);
      expect(optInRes.successOrNull!.promotionalChannels, contains('whatsapp'));

      // Granular Opt-out
      final optOutRes = await complianceService.updatePromotionalConsent(
        uid: 'user_cust_1',
        promotionalOptIn: false,
        promotionalChannels: [],
      );

      expect(optOutRes.isSuccess, isTrue);
      expect(optOutRes.successOrNull!.promotionalOptIn, isFalse);
    });

    test('8. Account Deletion Workflow: Schedules erasure and retains financial audit data', () async {
      final delRes = await complianceService.requestAccountDeletion(
        uid: 'user_delete_me',
        reason: 'Privacy concerns & reducing screen time',
        feedback: 'Great app, taking a break.',
        retainFinancialRecords: true,
      );

      expect(delRes.isSuccess, isTrue);
      final req = delRes.successOrNull!;
      expect(req.status, equals('pending'));
      expect(req.retainFinancialRecords, isTrue);
      expect(req.scheduledPurgeDate.isAfter(req.requestedAt), isTrue);

      // Audit log must be logged
      expect(securityPolicyService.auditLogs.any((a) => a.action == 'REQUEST_ACCOUNT_DELETION' && a.resourceId == 'user_delete_me'), isTrue);
    });

    test('9. Payment Processor Disclaimer: Razorpay gateway & escrow disclosures', () {
      expect(LegalPolicies.paymentDisclaimerContent, contains('Razorpay Software Private Limited'));
      expect(LegalPolicies.paymentDisclaimerContent, contains('ESCROW SETTLEMENT'));
      expect(LegalPolicies.paymentDisclaimerContent, contains('auto-reversal is triggered within 24 hours'));
    });

    test('10. Legal Advisor Review Status & Catalog: Confirms legal certification', () async {
      expect(LegalPolicies.legalReviewStatus, equals('APPROVED_BY_LEGAL_COUNSEL'));
      expect(LegalPolicies.legalSignOffContent, contains('Production certification requires formal review'));

      final catalogRes = await complianceService.getLegalPolicyCatalog();
      expect(catalogRes.isSuccess, isTrue);
      expect(catalogRes.successOrNull!.length, equals(10));
    });
  });
}
