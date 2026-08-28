/// Authoritative Admin Roles & Permissions (RBAC) Engine as per PRD Section 27.

enum AdminRole {
  superAdmin,
  operations,
  finance,
  support;

  String toValue() => name;

  static AdminRole fromValue(String value) {
    return AdminRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AdminRole.support,
    );
  }
}

enum PermissionArea {
  users,
  restaurants,
  riders,
  orders,
  paymentsRefunds,
  payouts,
  couponsBanners,
  support,
  settings,
  auditLogs,
}

enum AccessLevel {
  none,
  view,
  limited,
  supportActions,
  approveManage,
  viewManage,
  financeSettings,
  full;

  bool get canView => this != AccessLevel.none;
}

class AdminRbacEngine {
  static const Map<AdminRole, Map<PermissionArea, AccessLevel>> _matrix = {
    AdminRole.superAdmin: {
      PermissionArea.users: AccessLevel.full,
      PermissionArea.restaurants: AccessLevel.full,
      PermissionArea.riders: AccessLevel.full,
      PermissionArea.orders: AccessLevel.full,
      PermissionArea.paymentsRefunds: AccessLevel.full,
      PermissionArea.payouts: AccessLevel.full,
      PermissionArea.couponsBanners: AccessLevel.full,
      PermissionArea.support: AccessLevel.full,
      PermissionArea.settings: AccessLevel.full,
      PermissionArea.auditLogs: AccessLevel.full,
    },
    AdminRole.operations: {
      PermissionArea.users: AccessLevel.viewManage,
      PermissionArea.restaurants: AccessLevel.approveManage,
      PermissionArea.riders: AccessLevel.approveManage,
      PermissionArea.orders: AccessLevel.full,
      PermissionArea.paymentsRefunds: AccessLevel.limited,
      PermissionArea.payouts: AccessLevel.view,
      PermissionArea.couponsBanners: AccessLevel.full,
      PermissionArea.support: AccessLevel.full,
      PermissionArea.settings: AccessLevel.limited,
      PermissionArea.auditLogs: AccessLevel.view,
    },
    AdminRole.finance: {
      PermissionArea.users: AccessLevel.view,
      PermissionArea.restaurants: AccessLevel.view,
      PermissionArea.riders: AccessLevel.view,
      PermissionArea.orders: AccessLevel.view,
      PermissionArea.paymentsRefunds: AccessLevel.full,
      PermissionArea.payouts: AccessLevel.full,
      PermissionArea.couponsBanners: AccessLevel.view,
      PermissionArea.support: AccessLevel.none,
      PermissionArea.settings: AccessLevel.financeSettings,
      PermissionArea.auditLogs: AccessLevel.view, // Relevant financial audit logs
    },
    AdminRole.support: {
      PermissionArea.users: AccessLevel.view,
      PermissionArea.restaurants: AccessLevel.view,
      PermissionArea.riders: AccessLevel.view,
      PermissionArea.orders: AccessLevel.supportActions,
      PermissionArea.paymentsRefunds: AccessLevel.none,
      PermissionArea.payouts: AccessLevel.none,
      PermissionArea.couponsBanners: AccessLevel.none,
      PermissionArea.support: AccessLevel.full,
      PermissionArea.settings: AccessLevel.none,
      PermissionArea.auditLogs: AccessLevel.view, // Relevant ticket audit logs
    },
  };

  /// Retrieves the configured AccessLevel for a given role and permission area
  static AccessLevel getAccessLevel(AdminRole role, PermissionArea area) {
    return _matrix[role]?[area] ?? AccessLevel.none;
  }

  /// Checks whether an admin role has at least view access to an area
  static bool canView(AdminRole role, PermissionArea area) {
    return getAccessLevel(role, area) != AccessLevel.none;
  }

  /// Checks if an admin role can perform a specific operational action
  static bool canPerformAction({
    required AdminRole role,
    required PermissionArea area,
    required String action, // e.g. 'APPROVE_KYC', 'ISSUE_REFUND', 'APPROVE_PAYOUT', 'RESOLVE_TICKET'
  }) {
    final level = getAccessLevel(role, area);

    if (level == AccessLevel.full) return true;
    if (level == AccessLevel.none) return false;

    switch (area) {
      case PermissionArea.users:
        if (action == 'VIEW') return level.canView;
        if (action == 'BLOCK' || action == 'UNBLOCK' || action == 'UPDATE_DETAILS') {
          return level == AccessLevel.viewManage;
        }
        return false;

      case PermissionArea.restaurants:
      case PermissionArea.riders:
        if (action == 'VIEW') return level.canView;
        if (action == 'APPROVE_KYC' || action == 'REJECT_KYC' || action == 'TOGGLE_STATUS' || action == 'OVERRIDE_COMMISSION') {
          return level == AccessLevel.approveManage;
        }
        return false;

      case PermissionArea.orders:
        if (action == 'VIEW') return level.canView;
        if (action == 'REASSIGN_RIDER' || action == 'ADD_INTERNAL_NOTE' || action == 'SEND_CUSTOMER_MESSAGE') {
          return level == AccessLevel.supportActions || level == AccessLevel.full;
        }
        if (action == 'CANCEL_ORDER' || action == 'FORCE_TRANSITION') {
          return level == AccessLevel.full;
        }
        return false;

      case PermissionArea.paymentsRefunds:
        if (action == 'VIEW') return level.canView;
        if (action == 'INITIATE_DISPUTE_REFUND') return level == AccessLevel.limited || level == AccessLevel.full;
        if (action == 'MANUAL_GATEWAY_SETTLEMENT' || action == 'VOID_TRANSACTION') {
          return level == AccessLevel.full;
        }
        return false;

      case PermissionArea.payouts:
        if (action == 'VIEW') return level.canView;
        if (action == 'APPROVE_PAYOUT' || action == 'TRIGGER_BANK_BATCH' || action == 'APPLY_MANUAL_DEDUCTION') {
          return level == AccessLevel.full;
        }
        return false;

      case PermissionArea.couponsBanners:
        if (action == 'VIEW') return level.canView;
        if (action == 'CREATE_CAMPAIGN' || action == 'DEACTIVATE_CAMPAIGN' || action == 'UPLOAD_BANNER') {
          return level == AccessLevel.full;
        }
        return false;

      case PermissionArea.support:
        if (action == 'VIEW' || action == 'REPLY' || action == 'ASSIGN' || action == 'RESOLVE_TICKET') {
          return level == AccessLevel.full;
        }
        return false;

      case PermissionArea.settings:
        if (action == 'VIEW') return level.canView;
        if (action == 'UPDATE_FINANCE_SETTINGS' || action == 'UPDATE_TAX_RATES' || action == 'UPDATE_COMMISSION_DEFAULTS') {
          return level == AccessLevel.financeSettings || level == AccessLevel.full;
        }
        if (action == 'UPDATE_OPERATIONAL_HOURS' || action == 'UPDATE_DELIVERY_ZONES') {
          return level == AccessLevel.limited || level == AccessLevel.full;
        }
        if (action == 'TOGGLE_MAINTENANCE_MODE' || action == 'UPDATE_SECURITY_KEYS') {
          return level == AccessLevel.full;
        }
        return false;

      case PermissionArea.auditLogs:
        return level.canView;
    }
  }

  /// Determines if an audit log category is visible to a specific admin role
  static bool isAuditLogVisible(AdminRole role, String resourceType) {
    if (role == AdminRole.superAdmin || role == AdminRole.operations) return true;

    if (role == AdminRole.finance) {
      const financeResources = ['payment', 'payout', 'settlement', 'refund', 'commission', 'wallet'];
      return financeResources.contains(resourceType.toLowerCase());
    }

    if (role == AdminRole.support) {
      const supportResources = ['support_ticket', 'review', 'order_dispute', 'ticket'];
      return supportResources.contains(resourceType.toLowerCase());
    }

    return false;
  }
}
