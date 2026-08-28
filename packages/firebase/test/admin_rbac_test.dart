import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 27: Admin Roles & Permissions (RBAC) Tests', () {
    late SecurityPolicyService securityPolicyService;

    setUp(() {
      securityPolicyService = SecurityPolicyService();
    });

    test('1. Super Admin: Possesses Full Unrestricted Access across all 10 permission areas', () {
      for (final area in PermissionArea.values) {
        final level = AdminRbacEngine.getAccessLevel(AdminRole.superAdmin, area);
        expect(level, equals(AccessLevel.full));
        expect(AdminRbacEngine.canView(AdminRole.superAdmin, area), isTrue);
      }
    });

    test('2. Operations Role: Approve/manage KYC, full orders & support, view payouts, limited refunds', () {
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.users), equals(AccessLevel.viewManage));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.restaurants), equals(AccessLevel.approveManage));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.riders), equals(AccessLevel.approveManage));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.orders), equals(AccessLevel.full));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.paymentsRefunds), equals(AccessLevel.limited));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.payouts), equals(AccessLevel.view));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.couponsBanners), equals(AccessLevel.full));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.support), equals(AccessLevel.full));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.operations, PermissionArea.settings), equals(AccessLevel.limited));

      // KYC actions permitted
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.operations, area: PermissionArea.restaurants, action: 'APPROVE_KYC'), isTrue);
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.operations, area: PermissionArea.riders, action: 'APPROVE_KYC'), isTrue);

      // Payout approval blocked for Operations (only view)
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.operations, area: PermissionArea.payouts, action: 'APPROVE_PAYOUT'), isFalse);
    });

    test('3. Finance Role: Full payments/payouts/finance settings, view catalog, blocked support', () {
      expect(AdminRbacEngine.getAccessLevel(AdminRole.finance, PermissionArea.paymentsRefunds), equals(AccessLevel.full));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.finance, PermissionArea.payouts), equals(AccessLevel.full));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.finance, PermissionArea.settings), equals(AccessLevel.financeSettings));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.finance, PermissionArea.support), equals(AccessLevel.none));

      // Financial actions permitted
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.finance, area: PermissionArea.paymentsRefunds, action: 'MANUAL_GATEWAY_SETTLEMENT'), isTrue);
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.finance, area: PermissionArea.payouts, action: 'APPROVE_PAYOUT'), isTrue);
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.finance, area: PermissionArea.settings, action: 'UPDATE_FINANCE_SETTINGS'), isTrue);

      // Support & KYC actions blocked for Finance
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.finance, area: PermissionArea.support, action: 'RESOLVE_TICKET'), isFalse);
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.finance, area: PermissionArea.restaurants, action: 'APPROVE_KYC'), isFalse);
    });

    test('4. Support Role: Full support workspace, support order actions, blocked finance/settings', () {
      expect(AdminRbacEngine.getAccessLevel(AdminRole.support, PermissionArea.support), equals(AccessLevel.full));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.support, PermissionArea.orders), equals(AccessLevel.supportActions));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.support, PermissionArea.paymentsRefunds), equals(AccessLevel.none));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.support, PermissionArea.payouts), equals(AccessLevel.none));
      expect(AdminRbacEngine.getAccessLevel(AdminRole.support, PermissionArea.settings), equals(AccessLevel.none));

      // Support actions permitted
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.support, area: PermissionArea.support, action: 'RESOLVE_TICKET'), isTrue);
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.support, area: PermissionArea.orders, action: 'REASSIGN_RIDER'), isTrue);

      // Financial refunds and settings blocked for Support
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.support, area: PermissionArea.paymentsRefunds, action: 'MANUAL_GATEWAY_SETTLEMENT'), isFalse);
      expect(AdminRbacEngine.canPerformAction(role: AdminRole.support, area: PermissionArea.settings, action: 'TOGGLE_MAINTENANCE_MODE'), isFalse);
    });

    test('5. Security Policy Authorization Service: Grants permitted actions and rejects unauthorized attempts', () {
      // 1. Operations approving restaurant KYC -> Success
      final opAuth = securityPolicyService.authorizeAdminAction(
        role: AdminRole.operations,
        area: PermissionArea.restaurants,
        action: 'APPROVE_KYC',
      );
      expect(opAuth.isSuccess, isTrue);

      // 2. Support attempting to approve payouts -> Failure
      final supportPayoutAuth = securityPolicyService.authorizeAdminAction(
        role: AdminRole.support,
        area: PermissionArea.payouts,
        action: 'APPROVE_PAYOUT',
      );
      expect(supportPayoutAuth.isFailure, isTrue);
      expect(supportPayoutAuth.failureOrNull, isA<PermissionException>());

      // 3. Finance modifying finance settings -> Success
      final finSettingsAuth = securityPolicyService.authorizeAdminAction(
        role: AdminRole.finance,
        area: PermissionArea.settings,
        action: 'UPDATE_FINANCE_SETTINGS',
      );
      expect(finSettingsAuth.isSuccess, isTrue);
    });

    test('6. Role-Filtered Audit Logs: Scopes visibility according to RBAC matrix', () {
      // Seed audit logs of different types
      securityPolicyService.logPrivilegedAdminAction(
        actorId: 'admin_super',
        actorRole: UserRole.admin,
        action: 'SYSTEM_SETTINGS_UPDATE',
        resourceType: 'system_settings',
        resourceId: 'cfg_1',
      );
      securityPolicyService.logPrivilegedAdminAction(
        actorId: 'admin_fin',
        actorRole: UserRole.financeAdmin,
        action: 'APPROVE_PAYOUT_BATCH',
        resourceType: 'payout',
        resourceId: 'batch_901',
      );
      securityPolicyService.logPrivilegedAdminAction(
        actorId: 'agent_priya',
        actorRole: UserRole.supportAgent,
        action: 'RESOLVE_DISPUTE_TICKET',
        resourceType: 'support_ticket',
        resourceId: 't_101',
      );

      // Super Admin sees all logs
      final superLogs = securityPolicyService.getAuditLogsForRole(AdminRole.superAdmin);
      expect(superLogs.length, equals(3));

      // Finance sees only financial logs
      final finLogs = securityPolicyService.getAuditLogsForRole(AdminRole.finance);
      expect(finLogs.length, equals(1));
      expect(finLogs.first.resourceType, equals('payout'));

      // Support sees only support logs
      final supLogs = securityPolicyService.getAuditLogsForRole(AdminRole.support);
      expect(supLogs.length, equals(1));
      expect(supLogs.first.resourceType, equals('support_ticket'));
    });
  });
}
