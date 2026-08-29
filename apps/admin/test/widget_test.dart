import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:admin_web/main.dart';
import 'package:admin_web/screens/dashboard/components/kpi_metric_card.dart';
import 'package:admin_web/screens/dashboard/components/order_status_pipeline.dart';
import 'package:admin_web/screens/dashboard/components/revenue_analytics_chart.dart';
import 'package:admin_web/screens/dashboard/dashboard_overview_screen.dart';
import 'package:admin_web/screens/users/users_management_screen.dart';
import 'package:admin_web/screens/users/user_detail_modal.dart';
import 'package:admin_web/screens/users/block_user_dialog.dart';
import 'package:admin_web/screens/restaurants/restaurant_management_screen.dart';
import 'package:admin_web/screens/restaurants/restaurant_kyc_modal.dart';
import 'package:admin_web/screens/restaurants/restaurant_detail_modal.dart';
import 'package:admin_web/screens/riders/rider_management_screen.dart';
import 'package:admin_web/screens/riders/rider_kyc_modal.dart';
import 'package:admin_web/screens/riders/rider_detail_modal.dart';
import 'package:admin_web/screens/orders/order_operations_screen.dart';
import 'package:admin_web/screens/orders/order_detail_audit_modal.dart';
import 'package:admin_web/screens/orders/order_cancellation_dialog.dart';
import 'package:admin_web/screens/finance/finance_management_screen.dart';
import 'package:admin_web/screens/finance/settlement_slip_modal.dart';
import 'package:admin_web/screens/marketing/marketing_management_screen.dart';
import 'package:admin_web/screens/marketing/coupon_form_modal.dart';
import 'package:admin_web/screens/marketing/banner_form_modal.dart';
import 'package:admin_web/screens/support/support_management_screen.dart';
import 'package:admin_web/screens/support/support_ticket_workspace.dart';
import 'package:admin_web/screens/support/support_resolution_dialog.dart';
import 'package:admin_web/screens/settings/settings_management_screen.dart';

void main() {
  testWidgets('Admin web boots up and renders navigation rail and dashboard', (WidgetTester tester) async {
    // Set screen size for web layout
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const AdminWebDashboard());
    await tester.pumpAndSettle();

    expect(find.byType(AdminWebDashboard), findsOneWidget);
    expect(find.text('PriBite Admin'), findsOneWidget);
    expect(find.text('Dashboard KPIs'), findsOneWidget);
    expect(find.text('User Management'), findsOneWidget);
    expect(find.text('Restaurants KYC'), findsOneWidget);
    expect(find.text('Riders KYC'), findsOneWidget);
    expect(find.text('Order Operations'), findsOneWidget);
    expect(find.text('Finance & Settlements'), findsOneWidget);
    expect(find.text('Coupons & Banners'), findsOneWidget);
    expect(find.text('Support Tickets'), findsOneWidget);
    expect(find.text('Platform Settings'), findsOneWidget);

    // Verify Tab 0 content is active
    expect(find.text('Gross Merchandise Value (GMV)'), findsOneWidget);
    expect(find.text('Total Registered Customers'), findsOneWidget);
  });

  testWidgets('KpiMetricCard renders title, value, trend and handles tap', (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: KpiMetricCard(
          title: 'Total Revenue',
          value: '₹ 45,000',
          subtitle: 'Daily volume',
          icon: Icons.currency_rupee,
          iconColor: AppColors.primary,
          trendText: '+15.2%',
          isPositiveTrend: true,
          onTap: () => tapped = true,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Total Revenue'), findsOneWidget);
    expect(find.text('₹ 45,000'), findsOneWidget);
    expect(find.text('+15.2%'), findsOneWidget);
    expect(find.text('Daily volume'), findsOneWidget);

    await tester.tap(find.byType(KpiMetricCard));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('OrderStatusPipeline renders all 6 stage chips and active counts', (WidgetTester tester) async {
    String? tappedStage;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: OrderStatusPipeline(
          placedCount: 15,
          preparingCount: 20,
          readyCount: 12,
          onTheWayCount: 18,
          deliveredCount: 95,
          cancelledCount: 2,
          onStageTap: (stage) => tappedStage = stage,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('LIVE ORDER FULFILLMENT PIPELINE'), findsOneWidget);
    expect(find.text('65 Active Live Orders'), findsOneWidget);
    expect(find.text('Placed'), findsOneWidget);
    expect(find.text('Preparing'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('On The Way'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('95'), findsOneWidget);

    await tester.tap(find.text('Preparing'));
    await tester.pumpAndSettle();
    expect(tappedStage, equals('Preparing'));
  });

  testWidgets('RevenueAnalyticsChart renders 7-day trend bars and hourly demand curves', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: RevenueAnalyticsChart(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('7-DAY REVENUE & COMMISSION TREND'), findsOneWidget);
    expect(find.text('HOURLY DEMAND DISTRIBUTION'), findsOneWidget);
    expect(find.text('Dinner Peak (07 PM - 11 PM)'), findsOneWidget);
    expect(find.text('Lunch Rush (12 PM - 03 PM)'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
  });

  testWidgets('DashboardOverviewScreen toggles date filters and updates metrics', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: DashboardOverviewScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    // Default 'Today' filter
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This Month'), findsOneWidget);
    expect(find.text('₹ 2,48,500'), findsOneWidget);
    expect(find.text('128 Orders'), findsOneWidget);

    // Switch to 'This Month'
    await tester.tap(find.text('This Month'));
    await tester.pumpAndSettle();

    expect(find.text('₹ 98,40,000'), findsOneWidget);
    expect(find.text('5,820 Orders'), findsOneWidget);
  });

  testWidgets('UsersManagementScreen renders customer directory, search and status filter', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: UsersManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('CUSTOMER & USER DIRECTORY'), findsOneWidget);
    expect(find.text('Utkarsh Anand'), findsOneWidget);
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Aakash Verma'), findsOneWidget);
    expect(find.text('SUSPENDED'), findsOneWidget);

    // Search for Priya
    await tester.enterText(find.byType(TextField), 'Priya');
    await tester.pumpAndSettle();

    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Utkarsh Anand'), findsNothing);

    // Clear search
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    expect(find.text('Utkarsh Anand'), findsOneWidget);
  });

  testWidgets('UserDetailModal renders user details, LTV metrics, order history, and support tickets', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final user = AdminCustomerModel(
      uid: 'u_101',
      name: 'Simulated User',
      phone: '+919988776655',
      email: 'simulated@test.com',
      joinedDate: DateTime(2026, 1, 10),
      totalOrders: 12,
      lifetimeSpendMinor: 650000, // ₹6,500
      status: 'active',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              UserDetailModal.show(
                ctx,
                user: user,
                onUserUpdated: (_) {},
                onUserDeleted: () {},
              );
            },
            child: const Text('OPEN MODAL'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN MODAL'));
    await tester.pumpAndSettle();

    expect(find.text('Simulated User'), findsOneWidget);
    expect(find.text('+919988776655 • simulated@test.com'), findsOneWidget);
    expect(find.text('₹6,500.00'), findsOneWidget);
    expect(find.text('12 Orders'), findsOneWidget);

    // Verify Order History Tab
    expect(find.text('Spice Junction Biryani'), findsOneWidget);
    expect(find.text('BLOCK / SUSPEND'), findsOneWidget);

    // Switch to Support Tickets Tab
    await tester.tap(find.text('Support Tickets (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Missing Drink Item in Order #ORD_4891'), findsOneWidget);
    expect(find.text('RESOLVED'), findsOneWidget);

    // Switch to Saved Addresses Tab
    await tester.tap(find.text('Saved Addresses'));
    await tester.pumpAndSettle();

    expect(find.text('Home (Default)'), findsOneWidget);
  });

  testWidgets('BlockUserDialog prompts for reason and confirms suspension', (WidgetTester tester) async {
    String? capturedReason;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              BlockUserDialog.show(
                ctx,
                userName: 'Bad Actor',
                userPhone: '+919999988888',
                isCurrentlyBlocked: false,
                onConfirm: (r) => capturedReason = r,
              );
            },
            child: const Text('BLOCK USER'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('BLOCK USER'));
    await tester.pumpAndSettle();

    expect(find.text('Block / Suspend Customer'), findsOneWidget);
    expect(find.text('PRIMARY REASON FOR SUSPENSION *'), findsOneWidget);

    // Confirm Block
    await tester.tap(find.text('CONFIRM BLOCK ➔'));
    await tester.pumpAndSettle();

    expect(capturedReason, isNotNull);
    expect(capturedReason, contains('Abusive behavior towards riders/support'));
  });

  testWidgets('RestaurantManagementScreen renders status tabs, pending queue, and active partners', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: RestaurantManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('RESTAURANT PARTNER MANAGEMENT'), findsOneWidget);
    expect(find.text('Pending Approvals'), findsOneWidget);
    expect(find.text('Tandoori Nights & Grills'), findsOneWidget);
    expect(find.text('REVIEW KYC'), findsWidgets);

    // Switch to Active Partners tab
    await tester.tap(find.text('Active Partners (3)'));
    await tester.pumpAndSettle();

    expect(find.text('Spice Junction Biryani'), findsOneWidget);
    expect(find.text('Punjab Grill & Curry House'), findsOneWidget);
    expect(find.text('MANAGE STORE'), findsWidgets);
  });

  testWidgets('RestaurantKycModal audits legal documents and approves onboarding', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminRestaurantModel? approvedStore;

    const rest = AdminRestaurantModel(
      id: 'rest_kyc_01',
      ownerId: 'own_1',
      ownerName: 'Vikas Sharma',
      ownerPhone: '+919988112233',
      ownerEmail: 'vikas@store.com',
      name: 'Vikas Rasoi',
      description: 'North Indian cuisine',
      cuisines: ['North Indian'],
      lat: 12.97,
      lng: 77.59,
      address: 'Indiranagar, BLR',
      status: 'pending',
      fssaiLicense: '11223344556677',
      gstinNumber: '29ABCDE1234F1Z5',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              RestaurantKycModal.show(
                ctx,
                restaurant: rest,
                onApprove: (app) => approvedStore = app,
                onReject: (_) {},
              );
            },
            child: const Text('OPEN KYC'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN KYC'));
    await tester.pumpAndSettle();

    expect(find.text('Vikas Rasoi'), findsOneWidget);
    expect(find.text('FSSAI Food Safety License'), findsOneWidget);
    expect(find.text('GSTIN Tax Registration'), findsOneWidget);
    expect(find.text('Doc No: 11223344556677'), findsOneWidget);

    // Approve Partner
    await tester.tap(find.text('APPROVE & ONBOARD PARTNER ➔'));
    await tester.pumpAndSettle();

    expect(approvedStore, isNotNull);
    expect(approvedStore!.status, equals('approved'));
  });

  testWidgets('RestaurantDetailModal modifies commission rate override, views menu and moderates reviews', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminRestaurantModel? updatedStore;

    const rest = AdminRestaurantModel(
      id: 'rest_det_01',
      ownerId: 'own_2',
      ownerName: 'Chef Sanjay',
      ownerPhone: '+919876543210',
      ownerEmail: 'sanjay@rest.com',
      name: 'Spice Garden',
      description: 'Indian and Mughlai',
      cuisines: ['Indian', 'Mughlai'],
      lat: 12.97,
      lng: 77.59,
      address: 'Koramangala, BLR',
      status: 'approved',
      commissionRate: 15.0,
      fssaiLicense: '11223344550011',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              RestaurantDetailModal.show(
                ctx,
                restaurant: rest,
                onUpdated: (up) => updatedStore = up,
              );
            },
            child: const Text('OPEN DETAIL'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN DETAIL'));
    await tester.pumpAndSettle();

    expect(find.text('Spice Garden'), findsOneWidget);
    expect(find.text('PLATFORM COMMISSION TAKE-RATE'), findsOneWidget);
    expect(find.text('15.0% Commission'), findsOneWidget);

    // Switch to Menu Catalog
    await tester.tap(find.text('Menu Catalog'));
    await tester.pumpAndSettle();

    expect(find.text('Hyderabadi Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('Paneer Butter Masala'), findsOneWidget);

    // Switch to Reviews Moderation
    await tester.tap(find.text('Reviews Moderation'));
    await tester.pumpAndSettle();

    expect(find.text('Aman Gupta'), findsOneWidget);
    expect(find.text('APPROVE'), findsWidgets);
    expect(find.text('FLAG / HIDE'), findsWidgets);

    // Save Settings
    await tester.tap(find.text('SAVE CONFIG & COMMISSION ➔'));
    await tester.pumpAndSettle();

    expect(updatedStore, isNotNull);
  });

  testWidgets('RiderManagementScreen renders status tabs, pending queue, and active fleet', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: RiderManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('RIDER FLEET OPERATIONS & KYC'), findsOneWidget);
    expect(find.text('Pending KYC Approvals'), findsOneWidget);
    expect(find.text('Vikram Singh'), findsOneWidget);
    expect(find.text('REVIEW KYC'), findsWidgets);

    // Switch to Active Fleet tab
    await tester.tap(find.text('Active Fleet (3)'));
    await tester.pumpAndSettle();

    expect(find.text('Rohan Sharma'), findsOneWidget);
    expect(find.text('Alex Thompson'), findsOneWidget);
    expect(find.text('MANAGE FLEET & GPS'), findsWidgets);
  });

  testWidgets('RiderKycModal audits driving license, RC, and approves onboarding', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminRiderModel? approvedRider;

    const r = AdminRiderModel(
      uid: 'r_kyc_01',
      name: 'Prakash Rao',
      phone: '+919988114455',
      vehicleType: 'EV Scooter',
      vehicleNumber: 'KA-01-AB-1234',
      licenseNumber: 'KA0120220011223',
      status: 'pendingKyc',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              RiderKycModal.show(
                ctx,
                rider: r,
                onApprove: (app) => approvedRider = app,
                onReject: (_) {},
              );
            },
            child: const Text('OPEN RIDER KYC'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN RIDER KYC'));
    await tester.pumpAndSettle();

    expect(find.text('Prakash Rao'), findsWidgets);
    expect(find.text('Driving License (DL)'), findsOneWidget);
    expect(find.text('Vehicle Registration (RC)'), findsOneWidget);
    expect(find.text('Direct Payout Bank Account'), findsOneWidget);
    expect(find.text('Doc No: KA0120220011223'), findsOneWidget);

    // Approve Rider
    await tester.tap(find.text('APPROVE & ACTIVATE FLEET ➔'));
    await tester.pumpAndSettle();

    expect(approvedRider, isNotNull);
    expect(approvedRider!.status, equals('active'));
  });

  testWidgets('RiderDetailModal renders live GPS telematics, trip history, and toggles duty', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminRiderModel? updatedRider;

    const r = AdminRiderModel(
      uid: 'r_det_01',
      name: 'Rohan Sharma',
      phone: '+919876543210',
      vehicleType: 'EV Scooter',
      vehicleNumber: 'KA-01-EQ-9876',
      licenseNumber: 'KA0120180011223',
      status: 'active',
      isOnline: true,
      currentLat: 12.9716,
      currentLng: 77.5946,
      batteryPercent: 92,
      rating: 4.9,
      totalDeliveries: 412,
      totalEarningsMinor: 2845000,
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              RiderDetailModal.show(
                ctx,
                rider: r,
                onUpdated: (up) => updatedRider = up,
              );
            },
            child: const Text('OPEN RIDER DETAIL'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN RIDER DETAIL'));
    await tester.pumpAndSettle();

    expect(find.text('Rohan Sharma'), findsOneWidget);
    expect(find.text('LIVE FLEET GPS TELEMATICS'), findsOneWidget);
    expect(find.text('12.9716, 77.5946 (Indiranagar 100ft Rd, BLR)'), findsOneWidget);

    // Switch to Trip History Tab
    await tester.tap(find.text('Trip History'));
    await tester.pumpAndSettle();

    expect(find.text('Spice Junction Biryani'), findsOneWidget);
    expect(find.text('Punjab Grill'), findsOneWidget);

    // Switch to Earnings Tab
    await tester.tap(find.text('Earnings & Payouts'));
    await tester.pumpAndSettle();

    expect(find.text('Total Lifetime Earnings'), findsOneWidget);
    expect(find.text('Cash on Delivery (COD) Collected'), findsOneWidget);

    // Force Offline
    await tester.tap(find.text('FORCE OFFLINE'));
    await tester.pumpAndSettle();

    expect(updatedRider, isNotNull);
    expect(updatedRider!.isOnline, isFalse);
  });

  testWidgets('OrderOperationsScreen renders order list, search, and status filters', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: OrderOperationsScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('GLOBAL ORDER OPERATIONS & DISPATCH'), findsOneWidget);
    expect(find.text('#ORD_4891'), findsOneWidget);
    expect(find.text('#ORD_4820'), findsOneWidget);
    expect(find.text('AUDIT ORDER'), findsWidgets);

    // Search by Order ID
    await tester.enterText(find.byType(TextField), 'ORD_4820');
    await tester.pumpAndSettle();

    expect(find.text('#ORD_4820'), findsOneWidget);
    expect(find.text('#ORD_4891'), findsNothing);

    // Clear search
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    expect(find.text('#ORD_4891'), findsOneWidget);
  });

  testWidgets('OrderDetailAuditModal displays financial split, timeline, and reassigns courier', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminOrderAuditModel? updatedOrder;

    final o = AdminOrderAuditModel(
      id: 'ORD_9912',
      customerId: 'u_99',
      customerName: 'Kavita Iyer',
      customerPhone: '+919988771122',
      deliveryAddress: 'Indiranagar 100ft Road, Bengaluru',
      restaurantId: 'rest_01',
      restaurantName: 'Spice Junction Biryani',
      riderId: 'rider_01',
      riderName: 'Rohan Sharma',
      riderPhone: '+919876543210',
      itemsSummary: '2x Chicken Dum Biryani',
      subtotalMinor: 64000,
      grandTotalMinor: 71200,
      commissionMinor: 10680,
      status: OrderStatus.onTheWay,
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              OrderDetailAuditModal.show(
                ctx,
                order: o,
                onUpdated: (up) => updatedOrder = up,
              );
            },
            child: const Text('OPEN AUDIT'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN AUDIT'));
    await tester.pumpAndSettle();

    expect(find.text('#ORD_9912'), findsOneWidget);
    expect(find.text('Bill Total'), findsOneWidget);
    expect(find.text('Platform Take (15%)'), findsOneWidget);
    expect(find.text('₹712.00'), findsOneWidget);

    // Switch to Receipt Tab
    await tester.tap(find.text('Itemized Receipt'));
    await tester.pumpAndSettle();

    expect(find.text('2x Hyderabadi Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('Item Subtotal'), findsOneWidget);

    // Switch to Dispatch Interventions Tab
    await tester.tap(find.text('Support & Dispatch'));
    await tester.pumpAndSettle();

    expect(find.text('LINKED CUSTOMER SUPPORT TICKETS'), findsOneWidget);
    expect(find.text('Ticket #TCK_8912: Missing Beverage Item'), findsOneWidget);
    expect(find.text('REASSIGN COURIER'), findsOneWidget);

    // Reassign Courier
    await tester.tap(find.text('REASSIGN COURIER'));
    await tester.pumpAndSettle();

    expect(find.text('Alex Thompson (0.8 km away)'), findsOneWidget);
    await tester.tap(find.text('Alex Thompson (0.8 km away)'));
    await tester.pumpAndSettle();

    expect(updatedOrder, isNotNull);
    expect(updatedOrder!.riderName, equals('Alex Thompson'));
  });

  testWidgets('OrderCancellationDialog prompts for reason, refund type and confirms cancellation', (WidgetTester tester) async {
    String? capturedReason;
    String? capturedRefund;
    String? capturedRemarks;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              OrderCancellationDialog.show(
                ctx,
                orderId: 'ORD_4891',
                grandTotalMinor: 71200,
                onConfirm: (reason, refund, remarks) {
                  capturedReason = reason;
                  capturedRefund = refund;
                  capturedRemarks = remarks;
                },
              );
            },
            child: const Text('CANCEL ORDER'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('CANCEL ORDER'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Order Cancellation (#ORD_4891)'), findsOneWidget);
    expect(find.text('PRIMARY CANCELLATION REASON *'), findsOneWidget);
    expect(find.text('CUSTOMER REFUND DISPOSITION *'), findsOneWidget);

    // Confirm Cancellation
    await tester.tap(find.text('CONFIRM CANCELLATION & REFUND ➔'));
    await tester.pumpAndSettle();

    expect(capturedReason, isNotNull);
    expect(capturedRefund, isNotNull);
    expect(capturedRemarks, isNotNull);
  });

  testWidgets('FinanceManagementScreen renders 4 financial ledgers, metrics and handles tab switching', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: FinanceManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('FINANCE, SETTLEMENTS & COD RECONCILIATION'), findsOneWidget);
    expect(find.text('Gross Processed GMV'), findsOneWidget);
    expect(find.text('₹ 24,85,000.00'), findsOneWidget);
    expect(find.text('Platform Take (15%)'), findsOneWidget);
    expect(find.text('₹ 3,72,750.00'), findsOneWidget);
    expect(find.text('COD Cash Reconciled'), findsOneWidget);

    // Verify Gateway tab (Tab 0)
    expect(find.text('pay_Kj98124Hdk2'), findsOneWidget);
    expect(find.text('pay_Nm77123Lks9'), findsOneWidget);

    // Switch to Commission Ledger (Tab 1)
    await tester.tap(find.text('Platform Commission Ledger'));
    await tester.pumpAndSettle();

    expect(find.text('#ORD_4891 • Spice Junction Biryani'), findsOneWidget);
    expect(find.text('₹ 106.80'), findsOneWidget);

    // Switch to Restaurant Settlements (Tab 2)
    await tester.tap(find.text('Restaurant Settlements'));
    await tester.pumpAndSettle();

    expect(find.text('Spice Junction Biryani'), findsOneWidget);
    expect(find.text('Punjab Grill & Curry House'), findsOneWidget);
    expect(find.text('VIEW ADVICE SLIP'), findsWidgets);

    // Switch to Rider Payouts & COD (Tab 3)
    await tester.tap(find.text('Rider Payouts & COD'));
    await tester.pumpAndSettle();

    expect(find.text('Rohan Sharma'), findsOneWidget);
    expect(find.text('Alex Thompson'), findsOneWidget);
    expect(find.text('VIEW ADVICE SLIP'), findsWidgets);
  });

  testWidgets('SettlementSlipModal renders banking advice slip, deductions and UTR reference', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final slip = SettlementSlipModel(
      settlementId: 'SETT_REST_TEST_01',
      beneficiaryName: 'Spice Junction Biryani',
      beneficiaryType: 'Restaurant Partner',
      beneficiaryId: 'rest_01',
      bankName: 'HDFC Bank, Indiranagar',
      accountNumber: '•••••••• 1234',
      ifscCode: 'HDFC0001234',
      utrNumber: 'HDFCR5202608240098124',
      grossAmountMinor: 92400000,
      commissionDeductionMinor: 13860000,
      taxDeductionMinor: 924000,
      netPayableMinor: 77616000,
      processedAt: DateTime(2026, 8, 24, 11, 30),
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => SettlementSlipModal.show(ctx, slip: slip),
            child: const Text('OPEN SLIP'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN SLIP'));
    await tester.pumpAndSettle();

    expect(find.text('BANK SETTLEMENT ADVICE'), findsOneWidget);
    expect(find.text('Ref #SETT_REST_TEST_01'), findsOneWidget);
    expect(find.text('HDFCR5202608240098124'), findsOneWidget);
    expect(find.text('Less: Platform Commission (15% Net)'), findsOneWidget);
    expect(find.text('Net Deposited into Bank Account'), findsOneWidget);
    expect(find.text(CurrencyFormatter.formatMinor(77616000)), findsOneWidget);
  });

  testWidgets('MarketingManagementScreen renders coupons, banners, metrics and handles tab switching', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: MarketingManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('MARKETING, COUPONS & PROMOTIONAL BANNERS'), findsOneWidget);
    expect(find.text('Active Promo Coupons'), findsOneWidget);
    expect(find.text('Total Redemptions'), findsOneWidget);

    // Verify Coupons Tab (Tab 0)
    expect(find.text('WELCOME50'), findsOneWidget);
    expect(find.text('PRIBITEFEAST'), findsOneWidget);
    expect(find.text('CREATE NEW COUPON'), findsOneWidget);

    // Switch to Banners Tab (Tab 1)
    await tester.tap(find.textContaining('Home-Page Banner Campaigns'));
    await tester.pumpAndSettle();

    expect(find.text('HOMEPAGE PROMOTIONAL SLIDES'), findsOneWidget);
    expect(find.text('Royal Biryani Festival'), findsOneWidget);
    expect(find.text('Spice Junction Biryani Specials'), findsOneWidget);
    expect(find.text('CREATE BANNER CAMPAIGN'), findsOneWidget);
  });

  testWidgets('CouponFormModal creates a flat/percentage coupon with MOV and usage limits', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminCouponModel? savedCoupon;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              CouponFormModal.show(
                ctx,
                onSave: (c) => savedCoupon = c,
              );
            },
            child: const Text('OPEN COUPON FORM'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN COUPON FORM'));
    await tester.pumpAndSettle();

    expect(find.text('Create New Promo Coupon'), findsOneWidget);
    expect(find.text('COUPON CODE *'), findsOneWidget);
    expect(find.text('MINIMUM ORDER VALUE (₹) *'), findsOneWidget);

    // Save coupon
    await tester.tap(find.text('SAVE COUPON ➔'));
    await tester.pumpAndSettle();

    expect(savedCoupon, isNotNull);
    expect(savedCoupon!.code, equals('FEAST50'));
    expect(savedCoupon!.isActive, isTrue);
  });

  testWidgets('BannerFormModal creates homepage banner campaign with deep-link and priority', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminBannerModel? savedBanner;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              BannerFormModal.show(
                ctx,
                onSave: (b) => savedBanner = b,
              );
            },
            child: const Text('OPEN BANNER FORM'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN BANNER FORM'));
    await tester.pumpAndSettle();

    expect(find.text('Create Homepage Banner Campaign'), findsOneWidget);
    expect(find.text('CAMPAIGN TITLE *'), findsOneWidget);
    expect(find.text('DEEP-LINK ACTION *'), findsOneWidget);

    // Save banner
    await tester.tap(find.text('SAVE BANNER ➔'));
    await tester.pumpAndSettle();

    expect(savedBanner, isNotNull);
    expect(savedBanner!.title, equals('Royal Biryani Feast'));
    expect(savedBanner!.deepLinkType, equals('restaurant'));
  });

  testWidgets('SupportManagementScreen renders ticket inbox, priority filters and opens workspace', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SupportManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('SUPPORT TICKETING & DISPUTES DESK'), findsOneWidget);
    expect(find.text('#TCK_8912'), findsWidgets);
    expect(find.text('#TCK_8840'), findsOneWidget);
    expect(find.text('Missing Drink Item (2x Thums Up) in Delivery'), findsWidgets);

    // Search by Ticket ID
    await tester.enterText(find.byType(TextField).first, 'TCK_8840');
    await tester.pumpAndSettle();

    await tester.tap(find.text('#TCK_8840'));
    await tester.pumpAndSettle();

    expect(find.text('#TCK_8840'), findsWidgets);
    expect(find.text('#TCK_8710'), findsNothing);

    // Clear search
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    expect(find.text('#TCK_8710'), findsOneWidget);
  });

  testWidgets('SupportTicketWorkspace renders conversation, sends replies, internal notes and agent assignment', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    AdminSupportTicketModel? updatedTicket;

    final ticket = AdminSupportTicketModel(
      id: 'TCK_TEST_01',
      customerId: 'user_01',
      customerName: 'Utkarsh Anand',
      customerPhone: '+919876543210',
      linkedOrderId: 'ORD_4891',
      restaurantName: 'Spice Junction Biryani',
      orderAmountMinor: 71200,
      subject: 'Missing Drink Item in Delivery',
      priority: 'HIGH',
      status: 'IN_PROGRESS',
      assignedAgent: 'Sarah Jenkins (Lead)',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      messages: [
        AdminSupportMessage(
          id: 'msg_1',
          senderName: 'Utkarsh Anand',
          senderRole: 'Customer',
          message: 'My beverage was not delivered with food.',
          timestamp: DateTime.now(),
        ),
        AdminSupportMessage(
          id: 'msg_2',
          senderName: 'Admin Staff',
          senderRole: 'Support Agent',
          message: 'Customer is eligible for instant ₹80 refund.',
          timestamp: DateTime.now(),
          isInternalNote: true,
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SupportTicketWorkspace(
          ticket: ticket,
          onUpdated: (t) => updatedTicket = t,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('#TCK_TEST_01'), findsOneWidget);
    expect(find.text('Linked Order: #ORD_4891'), findsOneWidget);
    expect(find.text('My beverage was not delivered with food.'), findsOneWidget);

    // Switch to Internal Notes Tab
    await tester.tap(find.text('Internal Notes (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Customer is eligible for instant ₹80 refund.'), findsOneWidget);

    // Send public reply
    await tester.enterText(find.byType(TextField), 'We have issued the refund.');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(updatedTicket, isNotNull);
  });

  testWidgets('SupportResolutionDialog confirms ticket resolution with compensation notes', (WidgetTester tester) async {
    String? capturedDisp;
    String? capturedComp;
    String? capturedRemarks;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              SupportResolutionDialog.show(
                ctx,
                ticketId: 'TCK_8912',
                linkedOrderId: 'ORD_4891',
                onConfirm: (disp, comp, rem) {
                  capturedDisp = disp;
                  capturedComp = comp;
                  capturedRemarks = rem;
                },
              );
            },
            child: const Text('OPEN RESOLUTION'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN RESOLUTION'));
    await tester.pumpAndSettle();

    expect(find.text('Resolve Support Ticket (#TCK_8912)'), findsOneWidget);
    expect(find.text('RESOLUTION DISPOSITION *'), findsOneWidget);
    expect(find.text('CUSTOMER COMPENSATION DISPOSITION *'), findsOneWidget);

    // Confirm Resolution
    await tester.tap(find.text('CONFIRM RESOLUTION ➔'));
    await tester.pumpAndSettle();

    expect(capturedDisp, isNotNull);
    expect(capturedComp, isNotNull);
    expect(capturedRemarks, isNotNull);
  });

  testWidgets('SettingsManagementScreen renders all 6 configuration tabs, defaults and switches tabs', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SettingsManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('PLATFORM SETTINGS & CONFIGURATIONS'), findsOneWidget);
    expect(find.text('Commercial'), findsOneWidget);
    expect(find.text('Operations'), findsOneWidget);
    expect(find.text('Payments'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Templates'), findsOneWidget);
    expect(find.text('Feature Flags'), findsOneWidget);

    // Tab 0: Commercial & Pricing assertions
    expect(find.text('PLATFORM COMMISSION & CART BASELINES'), findsOneWidget);
    expect(find.text('DEFAULT COMMISSION TAKE-RATE (%)'), findsOneWidget);
    expect(find.text('DYNAMIC DELIVERY FEE PRICING MATRIX'), findsOneWidget);

    // Switch to Tab 1: Operations
    await tester.tap(find.text('Operations'));
    await tester.pumpAndSettle();

    expect(find.text('GEOFENCING & DISPATCH RADIUS'), findsOneWidget);
    expect(find.text('MAX OPERATIONAL DELIVERY RADIUS'), findsOneWidget);
    expect(find.text('FREE CANCELLATION WINDOW'), findsOneWidget);

    // Switch to Tab 2: Payments
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();

    expect(find.text('ONLINE PAYMENT GATEWAYS'), findsOneWidget);
    expect(find.text('Razorpay Online Gateway (Cards, UPI, Netbanking)'), findsOneWidget);
    expect(find.text('Enable Cash on Delivery (COD)'), findsOneWidget);

    // Switch to Tab 3: Support
    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();

    expect(find.text('CUSTOMER & MERCHANT CONTACT CHANNELS'), findsOneWidget);
    expect(find.text('CUSTOMER TOLL-FREE HELPLINE'), findsOneWidget);
    expect(find.text('FLEET EMERGENCY SOS LINE'), findsOneWidget);

    // Switch to Tab 4: Templates
    await tester.tap(find.text('Templates'));
    await tester.pumpAndSettle();

    expect(find.text('TRANSACTIONAL NOTIFICATION EVENT TEMPLATES'), findsOneWidget);
    expect(find.text('{customer_name}'), findsOneWidget);
    expect(find.text('{order_id}'), findsOneWidget);

    // Switch to Tab 5: Feature Flags
    await tester.tap(find.text('Feature Flags'));
    await tester.pumpAndSettle();

    expect(find.text('GLOBAL EMERGENCY MAINTENANCE MODE'), findsOneWidget);
    expect(find.text('Maintenance Mode (Global Kill-Switch)'), findsOneWidget);
    expect(find.text('Live GPS Courier Telematics & WebSockets'), findsOneWidget);
  });

  testWidgets('SettingsManagementScreen updates notification template and variable chips', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SettingsManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    // Switch to Templates tab
    await tester.tap(find.text('Templates'));
    await tester.pumpAndSettle();

    // Tap variable chip {restaurant_name}
    await tester.tap(find.text('{restaurant_name}'));
    await tester.pumpAndSettle();

    // Click Save Configuration
    await tester.tap(find.text('SAVE CONFIGURATION ➔'));
    await tester.pumpAndSettle();

    expect(find.text('Platform settings & configurations successfully updated!'), findsOneWidget);
  });

  testWidgets('SettingsManagementScreen toggles maintenance mode and saves platform configuration', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SettingsManagementScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    // Switch to Feature Flags
    await tester.tap(find.text('Feature Flags'));
    await tester.pumpAndSettle();

    // Toggle Maintenance Mode
    await tester.tap(find.text('Maintenance Mode (Global Kill-Switch)'));
    await tester.pumpAndSettle();

    expect(find.text('⚠️ GLOBAL MAINTENANCE MODE ACTIVE: All customer, restaurant, and rider apps are currently blocked from placing or dispatching orders.'), findsOneWidget);

    // Save Configuration
    await tester.tap(find.text('SAVE CONFIGURATION ➔'));
    await tester.pumpAndSettle();

    expect(find.text('Platform settings & configurations successfully updated!'), findsOneWidget);
  });
}
