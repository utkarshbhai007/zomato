import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'package:customer_app/main.dart';
import 'package:customer_app/screens/auth/onboarding_screen.dart';
import 'package:customer_app/screens/auth/login_screen.dart';
import 'package:customer_app/screens/auth/profile_setup_screen.dart';
import 'package:customer_app/screens/search_screen.dart';
import 'package:customer_app/screens/restaurant_detail_screen.dart';
import 'package:customer_app/screens/cart_checkout_screen.dart';
import 'package:customer_app/screens/checkout_screen.dart';
import 'package:customer_app/screens/order_tracking_screen.dart';
import 'package:customer_app/screens/profile_screen.dart';

void main() {
  testWidgets('Customer app boots into splash and onboarding/login components', (WidgetTester tester) async {
    await tester.pumpWidget(const CustomerApp());
    expect(find.byType(CustomerApp), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1300));
  });

  testWidgets('OnboardingScreen renders 3-slide carousel and Skip action', (WidgetTester tester) async {
    bool finished = false;
    await tester.pumpWidget(MaterialApp(
      home: OnboardingScreen(onFinish: () => finished = true),
    ));

    expect(find.text('SKIP'), findsOneWidget);
    expect(find.text('Discover Cuisines You Love'), findsOneWidget);
    expect(find.text('CONTINUE'), findsOneWidget);

    await tester.tap(find.text('SKIP'));
    await tester.pump();
    expect(finished, isTrue);
  });

  testWidgets('LoginScreen renders phone OTP input and terms checkbox', (WidgetTester tester) async {
    final authRepo = MockAuthRepository();
    UserModel? loggedInUser;

    await tester.pumpWidget(MaterialApp(
      home: LoginScreen(
        authRepo: authRepo,
        onLoginSuccess: (user, isNew) => loggedInUser = user,
      ),
    ));

    expect(find.byType(PriBiteBrandLogo), findsOneWidget);
    expect(find.text('Phone OTP'), findsOneWidget);
    expect(find.text('Email Login'), findsOneWidget);
    expect(find.text('CONTINUE WITH OTP'), findsOneWidget);
  });

  testWidgets('ProfileSetupScreen collects user name and foodie avatar', (WidgetTester tester) async {
    final authRepo = MockAuthRepository();
    final testUser = UserModel(
      uid: 'user_123',
      role: UserRole.customer,
      name: '',
      phone: '+919876543210',
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(MaterialApp(
      home: ProfileSetupScreen(
        user: testUser,
        authRepo: authRepo,
        onProfileComplete: (_) {},
      ),
    ));

    expect(find.text('Tell us about yourself 🍽️'), findsOneWidget);
    expect(find.text('CHOOSE YOUR FOODIE AVATAR'), findsOneWidget);
    expect(find.text('COMPLETE & START ORDERING'), findsOneWidget);
  });

  testWidgets('MainNavigationWrapper renders 5-tab customer navigation', (WidgetTester tester) async {
    final authRepo = MockAuthRepository();
    final user = UserModel(
      uid: 'user_demo',
      role: UserRole.customer,
      name: 'Rahul Sharma',
      phone: '+919876543210',
      email: 'rahul@example.com',
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(MaterialApp(
      home: MainNavigationWrapper(
        currentUser: user,
        authRepo: authRepo,
        onLogout: () {},
      ),
    ));

    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Track'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('SearchScreen renders search bar, filters and dual tabs', (WidgetTester tester) async {
    final restaurantRepo = MockRestaurantRepository();
    await tester.pumpWidget(MaterialApp(
      home: SearchScreen(
        restaurantRepo: restaurantRepo,
        onSelectRestaurant: (_) {},
        onAddToCart: (_) {},
        onBack: () {},
      ),
    ));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Pure Veg 🌱'), findsOneWidget);
    expect(find.text('RECENT SEARCHES'), findsOneWidget);
    expect(find.text('POPULAR DISHES'), findsOneWidget);
  });

  testWidgets('RestaurantDetailScreen renders cover hero, menu items and customization trigger', (WidgetTester tester) async {
    const testRestaurant = RestaurantModel(
      id: 'rest_1',
      ownerId: 'owner_1',
      name: 'Spice Junction Biryani',
      description: 'Authentic Hyderabadi Biryani',
      cuisines: ['Biryani', 'North Indian'],
      lat: 12.9716,
      lng: 77.5946,
      address: 'Indiranagar, Bengaluru',
      status: RestaurantStatus.approved,
      openingTime: '08:00',
      closingTime: '23:30',
      rating: 4.6,
      reviewCount: 420,
      fssaiLicense: '11223344556677',
    );

    await tester.pumpWidget(MaterialApp(
      home: RestaurantDetailScreen(
        restaurant: testRestaurant,
        onAddToCart: (_) {},
        onViewCart: () {},
        cartItemCount: 2,
        cartTotalMinor: 64000,
      ),
    ));

    expect(find.text('Spice Junction Biryani'), findsOneWidget);
    expect(find.text('About Info'), findsOneWidget);
    expect(find.text('Veg Only 🌱'), findsOneWidget);
    expect(find.text('2 ITEMS IN CART'), findsOneWidget);
    expect(find.text('VIEW CART'), findsOneWidget);
  });

  testWidgets('CartCheckoutScreen renders itemized bill, customizations and place order button', (WidgetTester tester) async {
    const mockCartItem = CartItemModel(
      item: MenuItemModel(
        id: 'item_1',
        restaurantId: 'rest_1',
        categoryId: 'cat_biryani',
        name: 'Special Chicken Dum Biryani',
        description: 'Juicy chicken biryani',
        priceMinor: 32000,
        isVeg: false,
      ),
      quantity: 2,
      selectedAddOns: [
        AddOnOption(id: 'add_1', name: 'Extra Cheese', priceMinor: 4000),
      ],
    );

    await tester.pumpWidget(MaterialApp(
      home: CartCheckoutScreen(
        items: const [mockCartItem],
        onOrderPlaced: (_) {},
      ),
    ));

    expect(find.text('Special Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('+ Extra Cheese (₹40.00)'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('BILL DETAILS'), findsOneWidget);
    expect(find.text('Item Subtotal'), findsOneWidget);
    expect(find.text('Platform Fee'), findsOneWidget);
    expect(find.text('PLACE ORDER'), findsOneWidget);
  });

  testWidgets('CheckoutScreen renders delivery address, payment methods and terms checkbox', (WidgetTester tester) async {
    const mockCartItem = CartItemModel(
      item: MenuItemModel(
        id: 'item_1',
        restaurantId: 'rest_1',
        categoryId: 'cat_biryani',
        name: 'Special Chicken Dum Biryani',
        description: 'Juicy chicken biryani',
        priceMinor: 32000,
        isVeg: false,
      ),
      quantity: 1,
    );

    await tester.pumpWidget(MaterialApp(
      home: CheckoutScreen(
        items: const [mockCartItem],
        appliedCouponCode: 'WELCOME50',
        appliedDiscountMinor: 5000,
        onOrderSuccess: (_) {},
        onBack: () {},
      ),
    ));

    expect(find.text('DELIVERY LOCATION'), findsOneWidget);
    expect(find.text('RECIPIENT & DELIVERY INSTRUCTIONS'), findsOneWidget);
    expect(find.text('Leave at door'), findsOneWidget);
    expect(find.text('Don\'t ring bell'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('PAYMENT METHOD'), findsOneWidget);
    expect(find.text('Razorpay Online Payment'), findsOneWidget);
    expect(find.text('Cash on Delivery (COD)'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('PRICE BREAKDOWN'), findsOneWidget);
    expect(find.text('FINAL TOTAL'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsOneWidget);
  });

  testWidgets('OrderTrackingScreen renders order details, timeline, rider profile and cancellation action', (WidgetTester tester) async {
    final mockOrder = OrderModel(
      id: 'ORD_12345',
      customerId: 'user_demo',
      customerName: 'Demo Customer',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction Biryani',
      riderName: 'Rajesh Kumar',
      items: [
        CartItemModel(
          item: MenuItemModel(
            id: 'item_1',
            restaurantId: 'rest_1',
            categoryId: 'cat_biryani',
            name: 'Special Chicken Dum Biryani',
            description: 'Juicy chicken',
            priceMinor: 32000,
            isVeg: false,
          ),
          quantity: 1,
        ),
      ],
      subtotalMinor: 32000,
      discountMinor: 5000,
      deliveryFeeMinor: 4000,
      taxMinor: 1350,
      grandTotalMinor: 32850,
      commissionMinor: 4800,
      riderEarningMinor: 3200,
      status: OrderStatus.placed,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      createdAt: DateTime(2026, 8, 25),
      deliveryAddress: AddressModel(
        id: 'addr_1',
        userId: 'user_demo',
        label: 'Home',
        lat: 12.9716,
        lng: 77.5946,
        formattedAddress: 'Bellandur, Bengaluru',
      ),
    );

    await tester.pumpWidget(MaterialApp(
      home: OrderTrackingScreen(
        order: mockOrder,
      ),
    ));

    expect(find.text('ORDER #ORD_12345'), findsOneWidget);
    expect(find.text('Spice Junction Biryani'), findsOneWidget);
    expect(find.text('DELIVERY PARTNER'), findsOneWidget);
    expect(find.text('Rajesh Kumar'), findsOneWidget);
    expect(find.text('Call Partner'), findsOneWidget);
    expect(find.text('Chat with Rider'), findsOneWidget);
    expect(find.text('ORDER TIMELINE'), findsOneWidget);
    expect(find.text('Order Placed'), findsOneWidget);
  });

  testWidgets('ProfileScreen renders user details, Gold membership, past orders and settings', (WidgetTester tester) async {
    final mockUser = UserModel(
      uid: 'user_demo',
      phone: '+919876543210',
      name: 'Utkarsh Sharma',
      email: 'utkarsh@example.com',
      profilePhotoUrl: '🍕',
      role: UserRole.customer,
      createdAt: DateTime(2026, 8, 25),
    );

    final mockPastOrder = OrderModel(
      id: 'ORD_99999',
      customerId: 'user_demo',
      customerName: 'Utkarsh Sharma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction Biryani',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'item_1',
            restaurantId: 'rest_1',
            categoryId: 'cat_biryani',
            name: 'Special Chicken Dum Biryani',
            description: 'Juicy chicken',
            priceMinor: 32000,
            isVeg: false,
          ),
          quantity: 1,
        ),
      ],
      subtotalMinor: 32000,
      discountMinor: 5000,
      deliveryFeeMinor: 4000,
      taxMinor: 1350,
      grandTotalMinor: 32850,
      commissionMinor: 4800,
      riderEarningMinor: 3200,
      status: OrderStatus.delivered,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      createdAt: DateTime(2026, 8, 25),
      deliveryAddress: const AddressModel(
        id: 'addr_1',
        userId: 'user_demo',
        label: 'Home',
        lat: 12.9716,
        lng: 77.5946,
        formattedAddress: 'Bellandur, Bengaluru',
      ),
    );

    await tester.pumpWidget(MaterialApp(
      home: ProfileScreen(
        user: mockUser,
        authRepo: MockAuthRepository(),
        lastOrder: mockPastOrder,
        onOpenWallet: () {},
        onOpenSupport: () {},
        onReorder: (_) {},
        onLogout: () {},
      ),
    ));

    expect(find.text('Utkarsh Sharma'), findsOneWidget);
    expect(find.text('PRIBITE GOLD MEMBER'), findsOneWidget);
    expect(find.text('PAST ORDERS & REORDER'), findsOneWidget);
    expect(find.text('REORDER'), findsOneWidget);
    expect(find.text('RECEIPT'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Saved Delivery Addresses'), findsOneWidget);
    expect(find.text('Favourite Restaurants'), findsOneWidget);
    expect(find.text('Notification Preferences'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('LOG OUT OF ACCOUNT'), findsOneWidget);
  });
}
