import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('MockAuthRepository', () {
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
