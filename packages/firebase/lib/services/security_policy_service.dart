import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';

class SecurityPolicyException implements Exception {
  final String message;
  final String? code;

  const SecurityPolicyException(this.message, {this.code});

  @override
  String toString() => 'SecurityPolicyException: $message (code: $code)';
}

class SecurityPolicyService {
  final List<AuditLogModel> _auditLogsInMemory = [];
  final StreamController<List<AuditLogModel>> _auditLogStreamController =
      StreamController<List<AuditLogModel>>.broadcast();

  Stream<List<AuditLogModel>> streamAuditLogs() {
    return _auditLogStreamController.stream;
  }

  List<AuditLogModel> get auditLogs => List.unmodifiable(_auditLogsInMemory);

  // ==========================================================================
  // Protected Fields Map per Collection
  // ==========================================================================
  static const Map<String, List<String>> clientProtectedFields = {
    AppConstants.collectionUsers: [
      'role',
      'isBlocked',
      'walletBalanceMinor',
      'emailVerified',
    ],
    AppConstants.collectionRestaurants: [
      'commissionRate',
      'status',
      'rating',
      'reviewCount',
    ],
    AppConstants.collectionRiders: [
      'status',
      'rating',
      'totalDeliveries',
      'drivingLicenseNumber',
    ],
    AppConstants.collectionOrders: [
      'subtotalMinor',
      'grandTotalMinor',
      'commissionMinor',
      'riderEarningMinor',
      'paymentStatus',
    ],
    AppConstants.collectionPayments: [
      'status',
      'amountMinor',
      'providerPaymentId',
      'providerSignature',
      'refundId',
    ],
    AppConstants.collectionPayouts: [
      'status',
      'amountMinor',
      'utrReference',
      'processedAt',
    ],
  };

  // ==========================================================================
  // 1. Role-Based Read Verification
  // ==========================================================================
  bool canUserRead({
    required UserRole userRole,
    required String collectionName,
    required String currentUserId,
    required Map<String, dynamic> resourceData,
  }) {
    // Admins can read everything
    if (userRole == UserRole.admin || userRole == UserRole.financeAdmin) {
      return true;
    }

    switch (collectionName) {
      case AppConstants.collectionUsers:
        return resourceData['uid'] == currentUserId;

      case AppConstants.collectionAddresses:
        return resourceData['userId'] == currentUserId;

      case AppConstants.collectionRestaurants:
      case AppConstants.collectionMenuCategories:
      case AppConstants.collectionMenuItems:
      case AppConstants.collectionCoupons:
      case AppConstants.collectionBanners:
      case AppConstants.collectionReviews:
      case AppConstants.collectionSettings:
        // Publicly readable collections
        return true;

      case AppConstants.collectionRiders:
        return true;

      case AppConstants.collectionOrders:
        return resourceData['customerId'] == currentUserId ||
            resourceData['restaurantId'] == currentUserId ||
            resourceData['riderId'] == currentUserId;

      case AppConstants.collectionCarts:
      case AppConstants.collectionCouponRedemptions:
      case AppConstants.collectionNotifications:
      case AppConstants.collectionDeviceTokens:
        return resourceData['userId'] == currentUserId ||
            resourceData['uid'] == currentUserId ||
            resourceData['recipientId'] == currentUserId;

      case AppConstants.collectionPayments:
        return resourceData['customerId'] == currentUserId;

      case AppConstants.collectionPayouts:
        return resourceData['recipientId'] == currentUserId;

      case AppConstants.collectionSupportTickets:
        return resourceData['createdBy'] == currentUserId ||
            resourceData['userId'] == currentUserId;

      case AppConstants.collectionAuditLogs:
        // Restricted exclusively to Admins
        return false;

      default:
        return false;
    }
  }

  // ==========================================================================
  // 2. Protected Fields Mutation Safeguard
  // ==========================================================================
  void assertNoProtectedFieldMutation({
    required String collectionName,
    required UserRole userRole,
    required Map<String, dynamic> currentData,
    required Map<String, dynamic> incomingData,
  }) {
    if (userRole == UserRole.admin || userRole == UserRole.financeAdmin) {
      // Elevated administrative actions permitted
      return;
    }

    final protectedKeys = clientProtectedFields[collectionName] ?? [];
    for (final key in protectedKeys) {
      if (incomingData.containsKey(key)) {
        final currentVal = currentData[key];
        final incomingVal = incomingData[key];
        if (currentVal != incomingVal) {
          throw SecurityPolicyException(
            'Security Violation: Mutation of protected field "$key" in collection "$collectionName" is prohibited for role "${userRole.name}".',
            code: 'PERMISSION_DENIED',
          );
        }
      }
    }
  }

  // ==========================================================================
  // 3. KYC Storage Document Access Control
  // ==========================================================================
  bool isKycAccessible({
    required String currentUserId,
    required UserRole userRole,
    required String documentOwnerId,
  }) {
    if (userRole == UserRole.admin || userRole == UserRole.financeAdmin) {
      return true;
    }
    return currentUserId == documentOwnerId;
  }

  // ==========================================================================
  // 4. Privileged Admin Mutation Audit Logging
  // ==========================================================================
  AuditLogModel logPrivilegedAdminAction({
    required String actorId,
    required UserRole actorRole,
    String? actorEmail,
    required String action,
    required String resourceType,
    required String resourceId,
    Map<String, dynamic>? beforeState,
    Map<String, dynamic>? afterState,
    String? ipAddress,
    String? userAgent,
  }) {
    final auditLog = AuditLogModel(
      id: 'audit_${DateTime.now().millisecondsSinceEpoch}_${_auditLogsInMemory.length + 1}',
      actorId: actorId,
      actorRole: actorRole,
      actorEmail: actorEmail ?? 'admin@zomato-clone.internal',
      action: action,
      resourceType: resourceType,
      resourceId: resourceId,
      beforeState: beforeState,
      afterState: afterState,
      ipAddress: ipAddress ?? '127.0.0.1',
      userAgent: userAgent ?? 'ZomatoAdminPortal/1.0',
      timestamp: DateTime.now(),
    );

    _auditLogsInMemory.insert(0, auditLog);
    _auditLogStreamController.add(List.unmodifiable(_auditLogsInMemory));
    return auditLog;
  }

  // ==========================================================================
  // 5. Admin RBAC Evaluation & Role-Filtered Audit Logs (PRD Section 27)
  // ==========================================================================
  Result<bool, AppException> authorizeAdminAction({
    required AdminRole role,
    required PermissionArea area,
    required String action,
  }) {
    final permitted = AdminRbacEngine.canPerformAction(
      role: role,
      area: area,
      action: action,
    );

    if (!permitted) {
      return Failure(PermissionException(
        'Admin Role ${role.name.toUpperCase()} lacks permission for action $action in area ${area.name.toUpperCase()}.',
      ));
    }

    return const Success(true);
  }

  List<AuditLogModel> getAuditLogsForRole(AdminRole role) {
    if (role == AdminRole.superAdmin || role == AdminRole.operations) {
      return List.unmodifiable(_auditLogsInMemory);
    }

    return List.unmodifiable(
      _auditLogsInMemory.where((log) => AdminRbacEngine.isAuditLogVisible(role, log.resourceType)),
    );
  }
}
