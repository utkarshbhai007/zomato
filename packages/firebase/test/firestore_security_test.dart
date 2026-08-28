import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 16: Firestore Security Model & RBAC Engine Tests', () {
    late SecurityPolicyService securityService;

    setUp(() {
      securityService = SecurityPolicyService();
    });

    test('1. Profile read isolation: Users may read only their own profile', () {
      final ownProfileData = {'uid': 'user_cust_01', 'name': 'Utkarsh', 'role': 'customer'};
      final otherProfileData = {'uid': 'user_cust_02', 'name': 'Other User', 'role': 'customer'};

      // Own profile -> Allowed
      expect(
        securityService.canUserRead(
          userRole: UserRole.customer,
          collectionName: AppConstants.collectionUsers,
          currentUserId: 'user_cust_01',
          resourceData: ownProfileData,
        ),
        isTrue,
      );

      // Other customer's profile -> Denied
      expect(
        securityService.canUserRead(
          userRole: UserRole.customer,
          collectionName: AppConstants.collectionUsers,
          currentUserId: 'user_cust_01',
          resourceData: otherProfileData,
        ),
        isFalse,
      );

      // Admin -> Allowed
      expect(
        securityService.canUserRead(
          userRole: UserRole.admin,
          collectionName: AppConstants.collectionUsers,
          currentUserId: 'admin_01',
          resourceData: otherProfileData,
        ),
        isTrue,
      );
    });

    test('2. Role escalation defense: Users cannot modify protected fields (role, isBlocked, walletBalance)', () {
      final currentData = {
        'uid': 'user_cust_01',
        'name': 'Utkarsh',
        'role': 'customer',
        'isBlocked': false,
        'walletBalanceMinor': 5000,
      };

      // Permitted update (name change)
      final validUpdate = {
        'uid': 'user_cust_01',
        'name': 'Utkarsh Anand',
        'role': 'customer',
        'isBlocked': false,
        'walletBalanceMinor': 5000,
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionUsers,
          userRole: UserRole.customer,
          currentData: currentData,
          incomingData: validUpdate,
        ),
        returnsNormally,
      );

      // Illicit update (customer attempts to escalate role to admin)
      final illicitRoleUpdate = {
        'uid': 'user_cust_01',
        'name': 'Utkarsh',
        'role': 'admin',
        'isBlocked': false,
        'walletBalanceMinor': 5000,
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionUsers,
          userRole: UserRole.customer,
          currentData: currentData,
          incomingData: illicitRoleUpdate,
        ),
        throwsA(isA<SecurityPolicyException>()),
      );

      // Illicit update (customer attempts to unblock or inflate wallet)
      final illicitWalletUpdate = {
        'uid': 'user_cust_01',
        'name': 'Utkarsh',
        'role': 'customer',
        'isBlocked': false,
        'walletBalanceMinor': 99999999,
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionUsers,
          userRole: UserRole.customer,
          currentData: currentData,
          incomingData: illicitWalletUpdate,
        ),
        throwsA(isA<SecurityPolicyException>()),
      );
    });

    test('3. Customer data isolation: Cart, addresses and tickets are isolated', () {
      final otherCart = {'userId': 'user_cust_02', 'items': []};
      final otherAddress = {'userId': 'user_cust_02', 'formattedAddress': 'MG Road'};
      final otherTicket = {'createdBy': 'user_cust_02', 'subject': 'Query'};

      expect(
        securityService.canUserRead(
          userRole: UserRole.customer,
          collectionName: AppConstants.collectionCarts,
          currentUserId: 'user_cust_01',
          resourceData: otherCart,
        ),
        isFalse,
      );

      expect(
        securityService.canUserRead(
          userRole: UserRole.customer,
          collectionName: AppConstants.collectionAddresses,
          currentUserId: 'user_cust_01',
          resourceData: otherAddress,
        ),
        isFalse,
      );

      expect(
        securityService.canUserRead(
          userRole: UserRole.customer,
          collectionName: AppConstants.collectionSupportTickets,
          currentUserId: 'user_cust_01',
          resourceData: otherTicket,
        ),
        isFalse,
      );
    });

    test('4. Restaurant data boundaries: Partner cannot mutate commission rate directly', () {
      final currentRest = {
        'id': 'rest_01',
        'name': 'Spice Junction',
        'commissionRate': 0.15,
        'status': 'approved',
      };

      final illicitCommissionMutation = {
        'id': 'rest_01',
        'name': 'Spice Junction',
        'commissionRate': 0.01, // Attempt to lower commission to 1%
        'status': 'approved',
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionRestaurants,
          userRole: UserRole.restaurantOwner,
          currentData: currentRest,
          incomingData: illicitCommissionMutation,
        ),
        throwsA(isA<SecurityPolicyException>()),
      );

      // Admin override is permitted
      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionRestaurants,
          userRole: UserRole.admin,
          currentData: currentRest,
          incomingData: illicitCommissionMutation,
        ),
        returnsNormally,
      );
    });

    test('5. Rider operational boundaries: Telematics allowed, status/license mutation blocked', () {
      final currentRider = {
        'uid': 'rider_01',
        'status': 'approved',
        'isOnline': true,
        'currentLat': 12.97,
        'currentLng': 77.59,
        'rating': 4.9,
      };

      // Valid telematics update
      final validLocationUpdate = {
        'uid': 'rider_01',
        'status': 'approved',
        'isOnline': true,
        'currentLat': 12.98,
        'currentLng': 77.60,
        'rating': 4.9,
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionRiders,
          userRole: UserRole.rider,
          currentData: currentRider,
          incomingData: validLocationUpdate,
        ),
        returnsNormally,
      );

      // Illicit rating mutation
      final illicitRatingUpdate = {
        'uid': 'rider_01',
        'status': 'approved',
        'isOnline': true,
        'currentLat': 12.98,
        'currentLng': 77.60,
        'rating': 5.0,
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionRiders,
          userRole: UserRole.rider,
          currentData: currentRider,
          incomingData: illicitRatingUpdate,
        ),
        throwsA(isA<SecurityPolicyException>()),
      );
    });

    test('6. Authoritative Order Protection: Clients cannot alter totals, commission or paymentStatus', () {
      final currentOrder = {
        'id': 'ORD_9910',
        'customerId': 'user_cust_01',
        'restaurantId': 'rest_01',
        'subtotalMinor': 50000,
        'grandTotalMinor': 56000,
        'commissionMinor': 7500,
        'paymentStatus': 'pending',
      };

      // Illicit price tampering
      final illicitPriceTampering = {
        'id': 'ORD_9910',
        'customerId': 'user_cust_01',
        'restaurantId': 'rest_01',
        'subtotalMinor': 1000, // Reduced from ₹500 to ₹10
        'grandTotalMinor': 1200,
        'commissionMinor': 7500,
        'paymentStatus': 'pending',
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionOrders,
          userRole: UserRole.customer,
          currentData: currentOrder,
          incomingData: illicitPriceTampering,
        ),
        throwsA(isA<SecurityPolicyException>()),
      );

      // Illicit payment status forgery
      final illicitPaymentForging = {
        'id': 'ORD_9910',
        'customerId': 'user_cust_01',
        'restaurantId': 'rest_01',
        'subtotalMinor': 50000,
        'grandTotalMinor': 56000,
        'commissionMinor': 7500,
        'paymentStatus': 'paid', // Fake paid status
      };

      expect(
        () => securityService.assertNoProtectedFieldMutation(
          collectionName: AppConstants.collectionOrders,
          userRole: UserRole.customer,
          currentData: currentOrder,
          incomingData: illicitPaymentForging,
        ),
        throwsA(isA<SecurityPolicyException>()),
      );
    });

    test('7. Storage KYC access control: Only document owner and admin can access KYC files', () {
      // Document owner access
      expect(
        securityService.isKycAccessible(
          currentUserId: 'rider_01',
          userRole: UserRole.rider,
          documentOwnerId: 'rider_01',
        ),
        isTrue,
      );

      // Third-party customer trying to view rider KYC
      expect(
        securityService.isKycAccessible(
          currentUserId: 'user_cust_01',
          userRole: UserRole.customer,
          documentOwnerId: 'rider_01',
        ),
        isFalse,
      );

      // Admin access
      expect(
        securityService.isKycAccessible(
          currentUserId: 'admin_01',
          userRole: UserRole.admin,
          documentOwnerId: 'rider_01',
        ),
        isTrue,
      );
    });

    test('8. Mandatory Audit Logging: Privileged admin actions create audit log records', () async {
      expect(securityService.auditLogs, isEmpty);

      // 1. Log restaurant KYC approval
      final log1 = securityService.logPrivilegedAdminAction(
        actorId: 'admin_01',
        actorRole: UserRole.admin,
        actorEmail: 'admin@zomato-clone.internal',
        action: 'APPROVE_RESTAURANT_KYC',
        resourceType: 'restaurant',
        resourceId: 'rest_01',
        beforeState: {'status': 'pending'},
        afterState: {'status': 'approved'},
      );

      expect(log1.action, equals('APPROVE_RESTAURANT_KYC'));
      expect(securityService.auditLogs.length, equals(1));

      // 2. Log manual refund intervention
      final log2 = securityService.logPrivilegedAdminAction(
        actorId: 'admin_01',
        actorRole: UserRole.admin,
        action: 'MANUAL_REFUND_OVERRIDE',
        resourceType: 'order',
        resourceId: 'ORD_9910',
        afterState: {'refundAmountMinor': 56000, 'reason': 'Spilled during transit'},
      );

      expect(log2.action, equals('MANUAL_REFUND_OVERRIDE'));
      expect(securityService.auditLogs.length, equals(2));

      // Verify audit logs collection read access is blocked for non-admins
      expect(
        securityService.canUserRead(
          userRole: UserRole.customer,
          collectionName: AppConstants.collectionAuditLogs,
          currentUserId: 'user_cust_01',
          resourceData: {},
        ),
        isFalse,
      );
    });
  });
}
