import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('MockAuthRepository & PRD 9.1 Auth Flows', () {
    test('sends OTP and verifies successfully with test code', () async {
      final authRepo = MockAuthRepository();

      final sendResult = await authRepo.sendPhoneOtp('+919876543210');
      expect(sendResult.isSuccess, isTrue);

      final verifyResult = await authRepo.verifyPhoneOtp(
        verificationId: sendResult.successOrNull!,
        smsCode: '123456',
        role: UserRole.customer,
      );

      expect(verifyResult.isSuccess, isTrue);
      expect(authRepo.currentUser?.phone, equals('+919876543210'));
    });

    test('signs up and signs in with email/password', () async {
      final authRepo = MockAuthRepository();

      final signUpRes = await authRepo.signUpWithEmailPassword(
        email: 'rahul@example.com',
        password: 'password123',
        name: 'Rahul Sharma',
        role: UserRole.customer,
      );
      expect(signUpRes.isSuccess, isTrue);
      expect(signUpRes.successOrNull?.name, equals('Rahul Sharma'));

      final signInRes = await authRepo.signInWithEmailPassword(
        email: 'rahul@example.com',
        password: 'password123',
      );
      expect(signInRes.isSuccess, isTrue);
    });

    test('supports Google and Apple social sign in', () async {
      final authRepo = MockAuthRepository();
      final googleRes = await authRepo.signInWithGoogle(role: UserRole.customer);
      expect(googleRes.isSuccess, isTrue);

      final appleRes = await authRepo.signInWithApple(role: UserRole.customer);
      expect(appleRes.isSuccess, isTrue);
    });

    test('updates user profile, saves consent and deletes account', () async {
      final authRepo = MockAuthRepository();
      await authRepo.signInWithGoogle(role: UserRole.customer);

      final updated = authRepo.currentUser!.copyWith(name: 'Rahul S.');
      final updateRes = await authRepo.updateProfile(updated);
      expect(updateRes.isSuccess, isTrue);
      expect(authRepo.currentUser?.name, equals('Rahul S.'));

      final consentRes = await authRepo.saveConsent(uid: updated.uid, termsAccepted: true, privacyAccepted: true);
      expect(consentRes.isSuccess, isTrue);

      final delRes = await authRepo.deleteAccount(updated.uid, reason: 'Privacy concerns');
      expect(delRes.isSuccess, isTrue);
      expect(authRepo.currentUser, isNull);
    });
  });

  group('MockRestaurantRepository', () {
    test('returns nearby restaurants and filters by search query', () async {
      final repo = MockRestaurantRepository();
      final result = await repo.getNearbyRestaurants(
        lat: 12.9716,
        lng: 77.5946,
        searchQuery: 'Spice',
      );

      expect(result.isSuccess, isTrue);
      expect(result.successOrNull!.length, equals(1));
      expect(result.successOrNull!.first.name, contains('Spice Junction'));
    });

    test('searchDishes finds matching menu items across restaurants', () async {
      final repo = MockRestaurantRepository();
      final biryaniResult = await repo.searchDishes('biryani');
      expect(biryaniResult.isSuccess, isTrue);
      expect(biryaniResult.successOrNull!.length, greaterThanOrEqualTo(2));
      expect(biryaniResult.successOrNull!.any((d) => d.name.contains('Chicken Dum Biryani')), isTrue);
      expect(biryaniResult.successOrNull!.any((d) => d.name.contains('Paneer Tikka Biryani')), isTrue);
    });

    test('submitRestaurantOnboarding saves restaurant and tracks status transitions', () async {
      final repo = MockRestaurantRepository();
      const mockRestaurant = RestaurantModel(
        id: 'rest_onboard_1',
        ownerId: 'owner_onboard_1',
        name: 'The Royal Biryani House',
        description: 'Authentic Hyderabadi Delicacies',
        cuisines: ['Biryani', 'Mughlai'],
        lat: 12.9716,
        lng: 77.5946,
        address: 'Indiranagar, Bengaluru',
        status: RestaurantStatus.pending,
        openingTime: '10:00',
        closingTime: '23:00',
        fssaiLicense: '11223344556677',
        bankAccountNumber: '123456789012',
        bankIfscCode: 'HDFC0001234',
        contactPhone: '+919876543210',
      );

      final submitRes = await repo.submitRestaurantOnboarding(mockRestaurant);
      expect(submitRes.isSuccess, isTrue);
      expect(submitRes.successOrNull?.status, equals(RestaurantStatus.pending));

      // Admin rejects with remark
      final rejectRes = await repo.updateRestaurantStatus(
        'rest_onboard_1',
        RestaurantStatus.rejected,
        adminRemarks: 'FSSAI document is blurry',
      );
      expect(rejectRes.isSuccess, isTrue);

      final ownerRestRes = await repo.getOwnerRestaurant('owner_onboard_1');
      expect(ownerRestRes.isSuccess, isTrue);
      expect(ownerRestRes.successOrNull?.status, equals(RestaurantStatus.rejected));
      expect(ownerRestRes.successOrNull?.adminRemarks, equals('FSSAI document is blurry'));
    });
  });

  group('MockOrderRepository Order Lifecycle', () {
    test('creates order and transitions state through state machine', () async {
      final repo = MockOrderRepository();
      const mockAddress = AddressModel(
        id: 'addr1',
        userId: 'user_demo',
        label: 'Home',
        lat: 12.97,
        lng: 77.59,
        formattedAddress: 'Indiranagar, Bengaluru',
      );

      const mockCartItem = CartItemModel(
        item: MenuItemModel(
          id: 'item1',
          restaurantId: 'rest_1',
          categoryId: 'cat1',
          name: 'Chicken Biryani',
          description: 'Special Biryani',
          priceMinor: 30000, // ₹300.00
          isVeg: false,
        ),
        quantity: 1,
      );

      final createResult = await repo.createOrder(
        restaurantId: 'rest_1',
        items: [mockCartItem],
        deliveryAddress: mockAddress,
        customerName: 'Demo Customer',
        customerPhone: '+919876543210',
      );

      expect(createResult.isSuccess, isTrue);
      final order = createResult.successOrNull!;
      expect(order.status, equals(OrderStatus.placed));
      expect(order.grandTotalMinor, greaterThan(0));

      // Transition: placed -> accepted
      final acceptResult = await repo.updateOrderStatus(
        orderId: order.id,
        newStatus: OrderStatus.accepted,
      );
      expect(acceptResult.isSuccess, isTrue);

      // Transition: accepted -> preparing
      final prepResult = await repo.updateOrderStatus(
        orderId: order.id,
        newStatus: OrderStatus.preparing,
      );
      expect(prepResult.isSuccess, isTrue);

      // Invalid transition: preparing -> delivered (Should fail!)
      final invalidResult = await repo.updateOrderStatus(
        orderId: order.id,
        newStatus: OrderStatus.delivered,
      );
      expect(invalidResult.isFailure, isTrue);
    });
  });
}
