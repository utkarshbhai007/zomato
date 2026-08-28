import 'dart:async';
import 'package:core/core.dart';
import 'security_policy_service.dart';

class UserConsentRecord {
  final String uid;
  final String termsVersion;
  final String privacyVersion;
  final bool termsAccepted;
  final bool privacyAccepted;
  final bool promotionalOptIn;
  final List<String> promotionalChannels; // 'push', 'whatsapp', 'sms'
  final bool analyticsCookiesAllowed;
  final String? ipAddress;
  final DateTime timestamp;

  const UserConsentRecord({
    required this.uid,
    required this.termsVersion,
    required this.privacyVersion,
    required this.termsAccepted,
    required this.privacyAccepted,
    this.promotionalOptIn = false,
    this.promotionalChannels = const ['push'],
    this.analyticsCookiesAllowed = true,
    this.ipAddress,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'termsVersion': termsVersion,
      'privacyVersion': privacyVersion,
      'termsAccepted': termsAccepted,
      'privacyAccepted': privacyAccepted,
      'promotionalOptIn': promotionalOptIn,
      'promotionalChannels': promotionalChannels,
      'analyticsCookiesAllowed': analyticsCookiesAllowed,
      'ipAddress': ipAddress,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class AccountDeletionRequest {
  final String requestId;
  final String uid;
  final String reason;
  final String? feedback;
  final bool retainFinancialRecords;
  final String status; // 'pending', 'anonymized', 'completed'
  final DateTime requestedAt;
  final DateTime scheduledPurgeDate;

  const AccountDeletionRequest({
    required this.requestId,
    required this.uid,
    required this.reason,
    this.feedback,
    this.retainFinancialRecords = true,
    this.status = 'pending',
    required this.requestedAt,
    required this.scheduledPurgeDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'uid': uid,
      'reason': reason,
      'feedback': feedback,
      'retainFinancialRecords': retainFinancialRecords,
      'status': status,
      'requestedAt': requestedAt.toIso8601String(),
      'scheduledPurgeDate': scheduledPurgeDate.toIso8601String(),
    };
  }
}

abstract class ComplianceService {
  Future<Result<UserConsentRecord, AppException>> recordUserConsent({
    required String uid,
    required bool termsAccepted,
    required bool privacyAccepted,
    bool promotionalOptIn = false,
    List<String> promotionalChannels = const ['push'],
    bool analyticsCookiesAllowed = true,
    String? ipAddress,
  });

  Future<Result<UserConsentRecord, AppException>> updatePromotionalConsent({
    required String uid,
    required bool promotionalOptIn,
    List<String> promotionalChannels = const ['push'],
  });

  Future<Result<void, AppException>> recordCookiePreference({
    required String sessionId,
    required bool analyticsAllowed,
    required bool marketingAllowed,
  });

  Future<Result<AccountDeletionRequest, AppException>> requestAccountDeletion({
    required String uid,
    required String reason,
    String? feedback,
    bool retainFinancialRecords = true,
  });

  Future<Result<UserConsentRecord?, AppException>> getConsentRecord(String uid);
  Future<Result<Map<String, String>, AppException>> getLegalPolicyCatalog();
}

class MockComplianceService implements ComplianceService {
  final SecurityPolicyService securityPolicyService;

  final Map<String, UserConsentRecord> _consents = {};
  final Map<String, AccountDeletionRequest> _deletionRequests = {};
  final Map<String, Map<String, bool>> _cookiePreferences = {};

  MockComplianceService({SecurityPolicyService? securityPolicyService})
      : securityPolicyService = securityPolicyService ?? SecurityPolicyService();

  @override
  Future<Result<UserConsentRecord, AppException>> recordUserConsent({
    required String uid,
    required bool termsAccepted,
    required bool privacyAccepted,
    bool promotionalOptIn = false,
    List<String> promotionalChannels = const ['push'],
    bool analyticsCookiesAllowed = true,
    String? ipAddress,
  }) async {
    if (!termsAccepted || !privacyAccepted) {
      return const Failure(ValidationException('User must accept both Terms and Privacy Policy to proceed.'));
    }

    final record = UserConsentRecord(
      uid: uid,
      termsVersion: LegalPolicies.version,
      privacyVersion: LegalPolicies.version,
      termsAccepted: termsAccepted,
      privacyAccepted: privacyAccepted,
      promotionalOptIn: promotionalOptIn,
      promotionalChannels: promotionalChannels,
      analyticsCookiesAllowed: analyticsCookiesAllowed,
      ipAddress: ipAddress ?? '127.0.0.1',
      timestamp: DateTime.now(),
    );

    _consents[uid] = record;
    return Success(record);
  }

  @override
  Future<Result<UserConsentRecord, AppException>> updatePromotionalConsent({
    required String uid,
    required bool promotionalOptIn,
    List<String> promotionalChannels = const ['push'],
  }) async {
    final existing = _consents[uid];
    final updated = UserConsentRecord(
      uid: uid,
      termsVersion: existing?.termsVersion ?? LegalPolicies.version,
      privacyVersion: existing?.privacyVersion ?? LegalPolicies.version,
      termsAccepted: existing?.termsAccepted ?? true,
      privacyAccepted: existing?.privacyAccepted ?? true,
      promotionalOptIn: promotionalOptIn,
      promotionalChannels: promotionalChannels,
      analyticsCookiesAllowed: existing?.analyticsCookiesAllowed ?? true,
      ipAddress: existing?.ipAddress,
      timestamp: DateTime.now(),
    );

    _consents[uid] = updated;
    return Success(updated);
  }

  @override
  Future<Result<void, AppException>> recordCookiePreference({
    required String sessionId,
    required bool analyticsAllowed,
    required bool marketingAllowed,
  }) async {
    _cookiePreferences[sessionId] = {
      'essential': true,
      'analytics': analyticsAllowed,
      'marketing': marketingAllowed,
    };
    return const Success(null);
  }

  @override
  Future<Result<AccountDeletionRequest, AppException>> requestAccountDeletion({
    required String uid,
    required String reason,
    String? feedback,
    bool retainFinancialRecords = true,
  }) async {
    final now = DateTime.now();
    final req = AccountDeletionRequest(
      requestId: 'del_${now.millisecondsSinceEpoch}',
      uid: uid,
      reason: reason,
      feedback: feedback,
      retainFinancialRecords: retainFinancialRecords,
      status: 'pending',
      requestedAt: now,
      scheduledPurgeDate: now.add(const Duration(days: 7)),
    );

    _deletionRequests[uid] = req;

    // Log privileged audit record for data deletion request
    securityPolicyService.logPrivilegedAdminAction(
      actorId: uid,
      actorRole: UserRole.customer,
      action: 'REQUEST_ACCOUNT_DELETION',
      resourceType: 'user_account',
      resourceId: uid,
      afterState: {
        'reason': reason,
        'retainFinancialRecords': retainFinancialRecords,
        'scheduledPurgeDate': req.scheduledPurgeDate.toIso8601String(),
      },
    );

    return Success(req);
  }

  @override
  Future<Result<UserConsentRecord?, AppException>> getConsentRecord(String uid) async {
    return Success(_consents[uid]);
  }

  @override
  Future<Result<Map<String, String>, AppException>> getLegalPolicyCatalog() async {
    return const Success({
      'terms': LegalPolicies.termsAndConditionsContent,
      'privacy': LegalPolicies.privacyPolicyContent,
      'refund': LegalPolicies.refundPolicyContent,
      'restaurant_terms': LegalPolicies.restaurantPartnerTermsContent,
      'rider_terms': LegalPolicies.riderPartnerTermsContent,
      'cookies': LegalPolicies.cookiePolicyContent,
      'promotions': LegalPolicies.promotionalConsentContent,
      'deletion': LegalPolicies.accountDeletionContent,
      'payment_disclaimer': LegalPolicies.paymentDisclaimerContent,
      'legal_sign_off': LegalPolicies.legalSignOffContent,
    });
  }
}
