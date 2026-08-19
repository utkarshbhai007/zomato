import 'dart:convert';
import 'package:core/core.dart';
import 'package:models/models.dart';

void main() {
  print('=====================================================');
  print('Generating Marketplace Seed Data for Firebase / Firestore');
  print('=====================================================\n');

  final now = DateTime.now();

  // 1. Users
  final users = [
    UserModel(
      uid: 'user_cust_1',
      role: UserRole.customer,
      name: 'Rahul Sharma',
      phone: '+919876543210',
      email: 'rahul@example.com',
      createdAt: now,
    ),
    UserModel(
      uid: 'user_owner_1',
      role: UserRole.restaurantOwner,
      name: 'Vikram Seth',
      phone: '+919876543211',
      email: 'vikram@spicejunction.com',
      createdAt: now,
    ),
    UserModel(
      uid: 'user_rider_1',
      role: UserRole.rider,
      name: 'Amit Kumar',
      phone: '+919876543212',
      email: 'amit.rider@foodexpress.com',
      createdAt: now,
    ),
    UserModel(
      uid: 'user_admin_1',
      role: UserRole.admin,
      name: 'Super Admin',
      phone: '+919876543213',
      email: 'admin@foodexpress.com',
      createdAt: now,
    ),
  ];

  // 2. Restaurants
  final restaurants = [
    const RestaurantModel(
      id: 'rest_spice_junction',
      ownerId: 'user_owner_1',
      name: 'Spice Junction Biryani & Curry',
      description: 'Authentic Hyderabadi Dum Biryani, Kebabs & North Indian Thalis',
      cuisines: ['Biryani', 'North Indian', 'Kebabs'],
      lat: 12.9716,
      lng: 77.5946,
      address: '100 Feet Road, Indiranagar, Bengaluru',
      status: RestaurantStatus.approved,
      openingTime: '08:00',
      closingTime: '23:30',
      rating: 4.6,
      reviewCount: 420,
      commissionRate: 0.15,
      fssaiLicense: '11223344556677',
      logoUrl: 'https://images.unsplash.com/photo-1589302168068-964664d93dc0',
      bannerUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8',
    ),
    const RestaurantModel(
      id: 'rest_green_leaf',
      ownerId: 'user_owner_2',
      name: 'Green Leaf Pure Veg Treat',
      description: 'Pure Vegetarian South Indian Tiffins, Crispy Dosa & Paneer Delights',
      cuisines: ['South Indian', 'Pure Veg', 'Chinese'],
      lat: 12.9720,
      lng: 77.5950,
      address: 'MG Road, Bengaluru',
      status: RestaurantStatus.approved,
      openingTime: '07:00',
      closingTime: '22:30',
      rating: 4.8,
      reviewCount: 890,
      commissionRate: 0.15,
      fssaiLicense: '99887766554433',
      logoUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd',
      bannerUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999',
    ),
  ];

  // 3. Menu Items
  final menuItems = [
    const MenuItemModel(
      id: 'item_biryani_chicken',
      restaurantId: 'rest_spice_junction',
      categoryId: 'cat_biryani',
      name: 'Special Chicken Dum Biryani',
      description: 'Slow-cooked aromatic long-grain basmati rice layered with juicy chicken and secret spices',
      priceMinor: 32000, // ₹320.00
      isVeg: false,
      isBestseller: true,
      addOnGroups: [
        AddOnGroup(
          id: 'group_raita',
          title: 'Choice of Raita / Extra Salan',
          isRequired: false,
          options: [
            AddOnOption(id: 'opt_1', name: 'Cucumber Mint Raita', priceMinor: 3000),
            AddOnOption(id: 'opt_2', name: 'Extra Mirchi Ka Salan', priceMinor: 4000),
          ],
        ),
      ],
    ),
    const MenuItemModel(
      id: 'item_paneer_biryani',
      restaurantId: 'rest_spice_junction',
      categoryId: 'cat_biryani',
      name: 'Paneer Tikka Biryani',
      description: 'Chargrilled cottage cheese cubes tossed in spicy tandoori masala and baked with fragrant rice',
      priceMinor: 28000, // ₹280.00
      isVeg: true,
      isBestseller: false,
    ),
    const MenuItemModel(
      id: 'item_butter_naan',
      restaurantId: 'rest_spice_junction',
      categoryId: 'cat_breads',
      name: 'Garlic Butter Naan',
      description: 'Fresh clay-oven tandoori naan brushed with garlic butter',
      priceMinor: 6000, // ₹60.00
      isVeg: true,
      isBestseller: false,
    ),
  ];

  // 4. Coupons
  final coupons = [
    CouponModel(
      id: 'coupon_welcome50',
      code: 'WELCOME50',
      type: CouponType.flat,
      value: 5000, // ₹50.00
      minOrderValueMinor: 20000, // ₹200.00
      maxDiscountMinor: 5000,
      perUserLimit: 1,
      validFrom: now.subtract(const Duration(days: 10)),
      validUntil: now.add(const Duration(days: 60)),
    ),
    CouponModel(
      id: 'coupon_flat100',
      code: 'FLAT100',
      type: CouponType.flat,
      value: 10000, // ₹100.00
      minOrderValueMinor: 40000, // ₹400.00
      maxDiscountMinor: 10000,
      perUserLimit: 1,
      validFrom: now.subtract(const Duration(days: 10)),
      validUntil: now.add(const Duration(days: 60)),
    ),
  ];

  print('Summary of Generated Seed Data:');
  print('- Users: ${users.length} profiles created');
  print('- Restaurants: ${restaurants.length} merchant profiles');
  print('- Menu Items: ${menuItems.length} dish items with add-ons');
  print('- Coupons: ${coupons.length} promotional campaign rules');

  final exportPayload = {
    'users': users.map((u) => u.toJson()).toList(),
    'restaurants': restaurants.map((r) => r.toJson()).toList(),
    'menu_items': menuItems.map((m) => m.toJson()).toList(),
    'coupons': coupons.map((c) => c.toJson()).toList(),
  };

  print('\nSample JSON Payload Preview:');
  print(const JsonEncoder.withIndent('  ').convert(exportPayload));

  print('\nSeed data generation complete successfully!');
}
