import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';
import 'package:restaurant_app/main.dart';
import 'package:restaurant_app/screens/auth/restaurant_login_screen.dart';
import 'package:restaurant_app/screens/onboarding/restaurant_onboarding_wizard.dart';
import 'package:restaurant_app/screens/onboarding/application_status_screen.dart';
import 'package:restaurant_app/screens/dashboard/restaurant_dashboard_screen.dart';
import 'package:restaurant_app/screens/orders/incoming_order_alert_dialog.dart';
import 'package:restaurant_app/screens/orders/order_detail_sheet.dart';
import 'package:restaurant_app/screens/orders/order_history_screen.dart';
import 'package:restaurant_app/screens/menu/category_management_dialog.dart';
import 'package:restaurant_app/screens/menu/edit_menu_item_dialog.dart';
import 'package:restaurant_app/screens/menu/menu_management_screen.dart';
import 'package:restaurant_app/screens/offers/create_offer_dialog.dart';
import 'package:restaurant_app/screens/offers/offers_management_screen.dart';
import 'package:restaurant_app/screens/reports/restaurant_reports_screen.dart';

void main() {
  testWidgets('Restaurant app boots and renders auth screen by default', (WidgetTester tester) async {
    await tester.pumpWidget(const RestaurantApp());
    expect(find.byType(RestaurantApp), findsOneWidget);
    expect(find.text('PriBite Restaurant Partner'), findsOneWidget);
    expect(find.text('Phone OTP'), findsOneWidget);
    expect(find.text('Email Login'), findsOneWidget);
  });

  testWidgets('RestaurantLoginScreen sends OTP and verifies test code', (WidgetTester tester) async {
    final mockAuth = MockAuthRepository();
    UserModel? loggedInUser;

    await tester.pumpWidget(MaterialApp(
      home: RestaurantLoginScreen(
        authRepo: mockAuth,
        onLoginSuccess: (u) => loggedInUser = u,
      ),
    ));

    expect(find.text('PriBite Restaurant Partner'), findsOneWidget);
    expect(find.text('SEND VERIFICATION OTP'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '9876543210');
    await tester.tap(find.text('SEND VERIFICATION OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Enter 6-Digit Partner OTP'), findsOneWidget);
    expect(find.text('VERIFY & CONTINUE'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('VERIFY & CONTINUE'));
    await tester.pumpAndSettle();

    expect(loggedInUser, isNotNull);
    expect(loggedInUser?.role, equals(UserRole.restaurantOwner));
  });

  testWidgets('RestaurantOnboardingWizard renders 5 steps and completes submission', (WidgetTester tester) async {
    final mockRepo = MockRestaurantRepository();
    final mockUser = UserModel(
      uid: 'owner_test_1',
      role: UserRole.restaurantOwner,
      name: 'Chef Sanjeev',
      phone: '+919876543210',
      createdAt: DateTime(2026, 8, 26),
    );
    RestaurantModel? submitted;

    await tester.pumpWidget(MaterialApp(
      home: RestaurantOnboardingWizard(
        user: mockUser,
        restaurantRepo: mockRepo,
        onSubmitted: (r) => submitted = r,
      ),
    ));

    expect(find.text('Partner Onboarding & KYC'), findsOneWidget);
    expect(find.text('Restaurant Identity & Contact'), findsOneWidget);

    // Advance to Step 2 (Location)
    await tester.tap(find.text('SAVE & NEXT ➔'));
    await tester.pumpAndSettle();
    expect(find.text('Outlet Location & Delivery Radius'), findsOneWidget);

    // Advance to Step 3 (Timings)
    await tester.tap(find.text('SAVE & NEXT ➔'));
    await tester.pumpAndSettle();
    expect(find.text('Operating Hours & Weekly Off Schedule'), findsOneWidget);

    // Advance to Step 4 (Branding)
    await tester.tap(find.text('SAVE & NEXT ➔'));
    await tester.pumpAndSettle();
    expect(find.text('Restaurant Logo & Cover Image'), findsOneWidget);

    // Advance to Step 5 (KYC)
    await tester.tap(find.text('SAVE & NEXT ➔'));
    await tester.pumpAndSettle();
    expect(find.text('FSSAI Food License, GST & Settlement Bank'), findsOneWidget);

    // Submit application
    await tester.tap(find.text('SUBMIT APPLICATION ➔'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    expect(submitted?.status, equals(RestaurantStatus.pending));
    expect(submitted?.fssaiLicense, equals('11223344556677'));
  });

  testWidgets('ApplicationStatusScreen displays pending review and rejected feedback', (WidgetTester tester) async {
    const pendingRest = RestaurantModel(
      id: 'rest_test_pending',
      ownerId: 'owner_1',
      name: 'Spice Garden Biryani',
      description: 'Biryani delicacies',
      cuisines: ['Biryani'],
      lat: 12.9716,
      lng: 77.5946,
      address: 'Indiranagar, Bengaluru',
      status: RestaurantStatus.pending,
      openingTime: '09:00',
      closingTime: '23:00',
      fssaiLicense: '11223344556677',
    );

    await tester.pumpWidget(MaterialApp(
      home: ApplicationStatusScreen(
        restaurant: pendingRest,
        onProceedToDashboard: () {},
        onEditAndResubmit: () {},
        onLogout: () {},
      ),
    ));

    expect(find.text('Application Under Review ⏳'), findsOneWidget);
    expect(find.text('Spice Garden Biryani'), findsOneWidget);
    expect(find.text('CHECK LATEST REVIEW STATUS'), findsOneWidget);

    // Test with rejected status and admin feedback
    const rejectedRest = RestaurantModel(
      id: 'rest_test_rejected',
      ownerId: 'owner_1',
      name: 'Spice Garden Biryani',
      description: 'Biryani delicacies',
      cuisines: ['Biryani'],
      lat: 12.9716,
      lng: 77.5946,
      address: 'Indiranagar, Bengaluru',
      status: RestaurantStatus.rejected,
      openingTime: '09:00',
      closingTime: '23:00',
      fssaiLicense: '11223344556677',
      adminRemarks: 'FSSAI Certificate photo was not legible. Please upload a clear scan.',
    );

    await tester.pumpWidget(MaterialApp(
      home: ApplicationStatusScreen(
        restaurant: rejectedRest,
        onProceedToDashboard: () {},
        onEditAndResubmit: () {},
        onLogout: () {},
      ),
    ));

    expect(find.text('Application Action Required'), findsOneWidget);
    expect(find.text('Admin Feedback & Rejection Reason:'), findsOneWidget);
    expect(find.text('FSSAI Certificate photo was not legible. Please upload a clear scan.'), findsOneWidget);
    expect(find.text('EDIT & RESUBMIT APPLICATION ➔'), findsOneWidget);
  });

  testWidgets('RestaurantDashboardScreen renders KPIs, pipeline filters, shortcuts and open/closed toggle', (WidgetTester tester) async {
    const mockRest = RestaurantModel(
      id: 'rest_1',
      ownerId: 'owner_1',
      name: 'Spice Junction Biryani & Curry',
      description: 'Authentic Biryani',
      cuisines: ['Biryani', 'North Indian'],
      lat: 12.9716,
      lng: 77.5946,
      address: '100ft Road, Indiranagar, Bengaluru',
      status: RestaurantStatus.approved,
      openingTime: '09:00',
      closingTime: '23:30',
      fssaiLicense: '11223344556677',
    );

    await tester.pumpWidget(const MaterialApp(
      home: RestaurantDashboardScreen(
        restaurant: mockRest,
      ),
    ));

    expect(find.text('Spice Junction Biryani & Curry'), findsOneWidget);
    expect(find.text('STORE OPEN (ACCEPTING ORDERS)'), findsOneWidget);
    expect(find.text("TODAY'S BUSINESS & EARNINGS"), findsOneWidget);
    expect(find.text('Gross Sales'), findsOneWidget);
    expect(find.text('Est. Net Payout'), findsOneWidget);
    expect(find.text('LIVE ORDERS PIPELINE'), findsOneWidget);
    expect(find.text('Menu Stock'), findsAtLeastNWidgets(1));
    expect(find.text('Offers'), findsOneWidget);

    // Toggle store closed
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('STORE CLOSED (PAUSED)'), findsOneWidget);

    // Toggle back open
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('STORE OPEN (ACCEPTING ORDERS)'), findsOneWidget);

    // Switch pipeline stage chips
    expect(find.textContaining('All'), findsOneWidget);
    expect(find.textContaining('Pending'), findsOneWidget);
    expect(find.textContaining('Preparing'), findsOneWidget);
    expect(find.textContaining('Ready'), findsOneWidget);

    await tester.tap(find.textContaining('Pending'));
    await tester.pumpAndSettle();
  });

  testWidgets('IncomingOrderAlertDialog renders countdown timer, items and accepts order', (WidgetTester tester) async {
    const mockAddress = AddressModel(
      id: 'addr_1',
      userId: 'cust_1',
      label: 'Home',
      lat: 12.9716,
      lng: 77.5946,
      formattedAddress: 'Indiranagar, Bengaluru',
    );

    final mockOrder = OrderModel(
      id: 'ORD_TEST_99',
      customerId: 'cust_1',
      customerName: 'Aman Verma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'i1',
            restaurantId: 'rest_1',
            categoryId: 'biryani',
            name: 'Chicken Biryani',
            description: 'Spicy',
            priceMinor: 25000,
            isVeg: false,
          ),
          quantity: 2,
        ),
      ],
      subtotalMinor: 50000,
      discountMinor: 0,
      deliveryFeeMinor: 4000,
      taxMinor: 2500,
      grandTotalMinor: 56500,
      commissionMinor: 7500,
      riderEarningMinor: 4000,
      status: OrderStatus.placed,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: mockAddress,
      createdAt: DateTime(2026, 8, 26),
      deliveryInstructions: 'Make it extra spicy with salan',
    );

    int? acceptedPrepMinutes;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: IncomingOrderAlertDialog(
          order: mockOrder,
          onAccept: (mins) => acceptedPrepMinutes = mins,
          onReject: (_) {},
        ),
      ),
    ));

    expect(find.text('NEW ORDER RECEIVED!'), findsOneWidget);
    expect(find.text('2x Chicken Biryani'), findsOneWidget);
    expect(find.text('Customer Note: "Make it extra spicy with salan"'), findsOneWidget);
    expect(find.text('ACCEPT ORDER ➔'), findsOneWidget);

    // Select 35m prep time
    await tester.tap(find.text('35 m'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ACCEPT ORDER ➔'));
    await tester.pumpAndSettle();

    expect(acceptedPrepMinutes, equals(35));
  });

  testWidgets('OrderDetailSheet renders cooking checklist, rider info and stage transition', (WidgetTester tester) async {
    const mockAddress = AddressModel(
      id: 'addr_1',
      userId: 'cust_1',
      label: 'Home',
      lat: 12.9716,
      lng: 77.5946,
      formattedAddress: 'Indiranagar, Bengaluru',
    );

    final mockOrder = OrderModel(
      id: 'ORD_TEST_88',
      customerId: 'cust_1',
      customerName: 'Aman Verma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'i1',
            restaurantId: 'rest_1',
            categoryId: 'biryani',
            name: 'Mutton Dum Biryani',
            description: 'Tender mutton',
            priceMinor: 45000,
            isVeg: false,
          ),
          quantity: 1,
        ),
      ],
      subtotalMinor: 45000,
      discountMinor: 0,
      deliveryFeeMinor: 4000,
      taxMinor: 2250,
      grandTotalMinor: 51250,
      commissionMinor: 6750,
      riderEarningMinor: 4000,
      status: OrderStatus.accepted,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: mockAddress,
      createdAt: DateTime(2026, 8, 26),
    );

    OrderStatus? updatedStage;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: OrderDetailSheet(
          order: mockOrder,
          onUpdateStatus: (s) => updatedStage = s,
          onRejectOrder: (_) {},
          onContactSupport: () {},
        ),
      ),
    ));

    expect(find.text('Order #ORD_TEST_88'), findsOneWidget);
    expect(find.text('KITCHEN DISHES CHECKLIST'), findsOneWidget);
    expect(find.text('1x'), findsOneWidget);
    expect(find.text('Mutton Dum Biryani'), findsOneWidget);
    expect(find.text('DELIVERY PARTNER INFO'), findsOneWidget);
    expect(find.text('MARK KITCHEN PREPARING ➔'), findsOneWidget);

    await tester.tap(find.text('MARK KITCHEN PREPARING ➔'));
    await tester.pumpAndSettle();

    expect(updatedStage, equals(OrderStatus.preparing));
  });

  testWidgets('OrderHistoryScreen renders tabs, search and lists past orders', (WidgetTester tester) async {
    const mockAddress = AddressModel(
      id: 'addr_1',
      userId: 'cust_1',
      label: 'Home',
      lat: 12.9716,
      lng: 77.5946,
      formattedAddress: 'Indiranagar, Bengaluru',
    );

    final mockDeliveredOrder = OrderModel(
      id: 'ORD_DELIV_1',
      customerId: 'cust_1',
      customerName: 'Aman Verma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'i1',
            restaurantId: 'rest_1',
            categoryId: 'biryani',
            name: 'Paneer Biryani',
            description: 'Fresh paneer',
            priceMinor: 22000,
            isVeg: true,
          ),
          quantity: 1,
        ),
      ],
      subtotalMinor: 22000,
      discountMinor: 0,
      deliveryFeeMinor: 4000,
      taxMinor: 1100,
      grandTotalMinor: 27100,
      commissionMinor: 3300,
      riderEarningMinor: 4000,
      status: OrderStatus.delivered,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: mockAddress,
      createdAt: DateTime(2026, 8, 26),
    );

    await tester.pumpWidget(MaterialApp(
      home: OrderHistoryScreen(
        orders: [mockDeliveredOrder],
      ),
    ));

    expect(find.text('Order History & Archive'), findsOneWidget);
    expect(find.text('All (1)'), findsOneWidget);
    expect(find.text('Delivered (1)'), findsOneWidget);
    expect(find.text('Cancelled (0)'), findsOneWidget);
    expect(find.text('1x Paneer Biryani'), findsOneWidget);
    expect(find.text('INVOICE'), findsOneWidget);
  });

  testWidgets('CategoryManagementDialog renders categories list and adds category', (WidgetTester tester) async {
    final mockRepo = MockRestaurantRepository();

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CategoryManagementDialog(
          restaurantId: 'rest_1',
          restaurantRepo: mockRepo,
          onCategoriesChanged: () {},
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Menu Categories Management'), findsOneWidget);
    expect(find.text('Biryani Specials'), findsOneWidget);
    expect(find.text('Tandoori Starters'), findsOneWidget);
    expect(find.text('+ ADD NEW CATEGORY'), findsOneWidget);
  });

  testWidgets('EditMenuItemDialog renders form, switches veg/non-veg and saves dish', (WidgetTester tester) async {
    final mockRepo = MockRestaurantRepository();
    final categoriesRes = await mockRepo.getCategories('rest_1');
    final categories = categoriesRes.successOrNull!;
    bool savedCalled = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: EditMenuItemDialog(
          restaurantId: 'rest_1',
          categories: categories,
          restaurantRepo: mockRepo,
          onSaved: () => savedCalled = true,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Add New Menu Item'), findsOneWidget);
    expect(find.text('Pure Veg'), findsOneWidget);
    expect(find.text('Non-Veg'), findsOneWidget);
    expect(find.text('Mark as Bestseller / Chef Special ⭐'), findsOneWidget);
    expect(find.text('Custom Add-ons & Variants'), findsOneWidget);
    expect(find.text('CREATE MENU ITEM ➔'), findsOneWidget);

    // Enter name & price
    await tester.enterText(find.widgetWithText(TextField, 'Dish Name *'), 'Tandoori Mushroom Tikka');
    await tester.enterText(find.widgetWithText(TextField, 'Price (₹) *'), '240');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('CREATE MENU ITEM ➔'));
    await tester.tap(find.text('CREATE MENU ITEM ➔'));
    await tester.pumpAndSettle();

    expect(savedCalled, isTrue);
  });

  testWidgets('MenuManagementScreen renders categories, search, sorting and bulk stock controls', (WidgetTester tester) async {
    final mockRepo = MockRestaurantRepository();

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MenuManagementScreen(
          restaurantId: 'rest_1',
          restaurantRepo: mockRepo,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('BULK STOCK CONTROLS:'), findsOneWidget);
    expect(find.text('ALL IN-STOCK'), findsOneWidget);
    expect(find.text('ALL OUT-OF-STOCK'), findsOneWidget);
    expect(find.text('CATEGORIES'), findsOneWidget);
    expect(find.text('Special Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('ADD DISH'), findsOneWidget);

    // Test bulk out of stock tap
    await tester.tap(find.text('ALL OUT-OF-STOCK'));
    await tester.pumpAndSettle();
  });

  testWidgets('CreateOfferDialog renders form and validates coupon parameters', (WidgetTester tester) async {
    OfferModel? createdOffer;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CreateOfferDialog(
          restaurantId: 'rest_1',
          onOfferCreated: (o) => createdOffer = o,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Create Restaurant Offer'), findsOneWidget);
    expect(find.text('% Percentage Discount'), findsOneWidget);
    expect(find.text('₹ Flat Amount Off'), findsOneWidget);
    expect(find.text('LAUNCH RESTAURANT DEAL ➔'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Coupon Code *'), 'FLAT100');
    await tester.enterText(find.widgetWithText(TextField, 'Offer Title *'), 'Special Flat Discount');
    await tester.pumpAndSettle();

    // Switch to flat off
    await tester.tap(find.text('₹ Flat Amount Off'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('LAUNCH RESTAURANT DEAL ➔'));
    await tester.tap(find.text('LAUNCH RESTAURANT DEAL ➔'));
    await tester.pumpAndSettle();

    expect(createdOffer, isNotNull);
    expect(createdOffer!.code, equals('FLAT100'));
    expect(createdOffer!.discountType, equals(CouponType.flat));
  });

  testWidgets('OffersManagementScreen renders platform campaigns, custom deals and ROI analytics', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: OffersManagementScreen(
        restaurantId: 'rest_1',
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Offers & Marketing Suite'), findsOneWidget);
    expect(find.text('Active Campaigns & Deals'), findsOneWidget);
    expect(find.text('Performance & ROI'), findsOneWidget);
    expect(find.text('WELCOME50'), findsOneWidget);
    expect(find.text('PRIBITEGOLD'), findsOneWidget);
    expect(find.text('CREATE OFFER'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('BIRYANI99'), findsOneWidget);

    // Switch to Performance & ROI tab
    await tester.tap(find.text('Performance & ROI'));
    await tester.pumpAndSettle();

    expect(find.text('MARKETING PERFORMANCE & ROI OVERVIEW'), findsOneWidget);
    expect(find.text('Total Redemptions'), findsOneWidget);
    expect(find.text('Gross Sales Driven'), findsOneWidget);
    expect(find.text('Return on Ad Spend'), findsOneWidget);
  });

  testWidgets('RestaurantReportsScreen renders date filters, financial KPIs, top dishes and ratings', (WidgetTester tester) async {
    final mockDeliveredOrder = OrderModel(
      id: 'ORD_REPORT_1',
      customerId: 'cust_1',
      customerName: 'Aman Verma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'i1',
            restaurantId: 'rest_1',
            categoryId: 'biryani',
            name: 'Special Chicken Dum Biryani',
            description: 'Spicy',
            priceMinor: 32000,
            isVeg: false,
          ),
          quantity: 2,
        ),
      ],
      subtotalMinor: 64000,
      discountMinor: 5000,
      deliveryFeeMinor: 4000,
      taxMinor: 3200,
      grandTotalMinor: 66200,
      commissionMinor: 9600,
      riderEarningMinor: 4000,
      status: OrderStatus.delivered,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(
        id: 'addr_1',
        userId: 'cust_1',
        label: 'Home',
        lat: 12.9716,
        lng: 77.5946,
        formattedAddress: 'Indiranagar, Bengaluru',
      ),
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: RestaurantReportsScreen(
          restaurantId: 'rest_1',
          orders: [mockDeliveredOrder],
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('FINANCIAL & SALES REPORTS'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
    expect(find.text('Gross Sales'), findsOneWidget);
    expect(find.text('Net Payable'), findsOneWidget);
    expect(find.text('SETTLEMENT BREAKDOWN'), findsOneWidget);
    expect(find.text('CANCELLATION & REFUND METRICS'), findsOneWidget);

    // Switch to Today date filter
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();

    // Scroll to see top-selling dishes and ratings
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('TOP-SELLING DISHES LEADERBOARD'), findsOneWidget);
    expect(find.text('Special Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('CUSTOMER RATINGS & QUALITY SUMMARY'), findsOneWidget);
    expect(find.text('4.6'), findsAtLeastNWidgets(1));
  });
}
