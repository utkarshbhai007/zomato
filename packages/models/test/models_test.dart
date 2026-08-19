import 'package:test/test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';

void main() {
  group('UserModel Serialization', () {
    test('serializes and deserializes UserModel correctly', () {
      final now = DateTime.now();
      final user = UserModel(
        uid: 'user123',
        role: UserRole.customer,
        name: 'John Doe',
        phone: '+919876543210',
        email: 'john@example.com',
        createdAt: now,
      );

      final json = user.toJson();
      final deserialized = UserModel.fromJson(json);

      expect(deserialized.uid, equals('user123'));
      expect(deserialized.role, equals(UserRole.customer));
      expect(deserialized.name, equals('John Doe'));
      expect(deserialized.phone, equals('+919876543210'));
      expect(deserialized.email, equals('john@example.com'));
    });
  });

  group('Cart & CartItem Calculations', () {
    test('calculates cart item total with add-ons', () {
      const menuItem = MenuItemModel(
        id: 'item1',
        restaurantId: 'rest1',
        categoryId: 'cat1',
        name: 'Paneer Butter Masala',
        description: 'Rich paneer gravy',
        priceMinor: 25000, // ₹250.00
        isVeg: true,
      );

      const addOn = AddOnOption(
        id: 'addon1',
        name: 'Extra Cheese',
        priceMinor: 3000, // ₹30.00
      );

      const cartItem = CartItemModel(
        item: menuItem,
        quantity: 2,
        selectedAddOns: [addOn],
      );

      expect(cartItem.unitPriceMinor, equals(28000)); // ₹280.00
      expect(cartItem.itemTotalMinor, equals(56000)); // ₹560.00
    });

    test('calculates cart subtotal across multiple items', () {
      final cart = CartModel(
        userId: 'user1',
        restaurantId: 'rest1',
        updatedAt: DateTime.now(),
        items: [
          const CartItemModel(
            item: MenuItemModel(
              id: 'm1',
              restaurantId: 'rest1',
              categoryId: 'c1',
              name: 'Naan',
              description: '',
              priceMinor: 4000,
              isVeg: true,
            ),
            quantity: 3, // 12000
          ),
          const CartItemModel(
            item: MenuItemModel(
              id: 'm2',
              restaurantId: 'rest1',
              categoryId: 'c1',
              name: 'Dal Makhani',
              description: '',
              priceMinor: 20000,
              isVeg: true,
            ),
            quantity: 1, // 20000
          ),
        ],
      );

      expect(cart.itemsSubtotalMinor, equals(32000)); // ₹320.00
    });
  });

  group('Coupon Discount Calculation', () {
    test('calculates flat coupon discount correctly', () {
      final coupon = CouponModel(
        id: 'c1',
        code: 'WELCOME50',
        type: CouponType.flat,
        value: 5000, // ₹50.00
        minOrderValueMinor: 20000, // ₹200.00
        validFrom: DateTime.now().subtract(const Duration(days: 1)),
        validUntil: DateTime.now().add(const Duration(days: 1)),
      );

      expect(coupon.calculateDiscount(30000), equals(5000));
      expect(coupon.calculateDiscount(15000), equals(0)); // below min order value
    });

    test('calculates percentage coupon discount with cap', () {
      final coupon = CouponModel(
        id: 'c2',
        code: 'DISCOUNT20',
        type: CouponType.percentage,
        value: 20, // 20%
        minOrderValueMinor: 10000,
        maxDiscountMinor: 6000, // max ₹60.00
        validFrom: DateTime.now().subtract(const Duration(days: 1)),
        validUntil: DateTime.now().add(const Duration(days: 1)),
      );

      expect(coupon.calculateDiscount(20000), equals(4000)); // 20% of 200 = 40
      expect(coupon.calculateDiscount(50000), equals(6000)); // 20% of 500 = 100, capped at 60
    });
  });
}
