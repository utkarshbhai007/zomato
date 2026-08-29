import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';
import 'package:rider_app/main.dart';
import 'package:rider_app/screens/auth/rider_login_screen.dart';
import 'package:rider_app/screens/onboarding/rider_onboarding_wizard.dart';
import 'package:rider_app/screens/onboarding/rider_status_screen.dart';
import 'package:rider_app/screens/duty/location_permission_dialog.dart';
import 'package:rider_app/screens/duty/duty_toggle_bar.dart';
import 'package:rider_app/screens/duty/availability_settings_screen.dart';
import 'package:rider_app/screens/jobs/incoming_job_alert_dialog.dart';
import 'package:rider_app/screens/jobs/cod_collection_dialog.dart';
import 'package:rider_app/screens/jobs/proof_of_delivery_dialog.dart';
import 'package:rider_app/screens/jobs/active_delivery_screen.dart';
import 'package:rider_app/screens/earnings/payout_settlement_slip_dialog.dart';
import 'package:rider_app/screens/earnings/rider_earnings_screen.dart';

void main() {
  testWidgets('Rider app boots and renders auth screen by default', (WidgetTester tester) async {
    await tester.pumpWidget(const RiderApp());
    await tester.pumpAndSettle();

    expect(find.byType(RiderApp), findsOneWidget);
    expect(find.text('PriBite Delivery Fleet'), findsOneWidget);
    expect(find.text('Enter Mobile Number'), findsOneWidget);
    expect(find.text('Daily\nPayouts'), findsOneWidget);
  });

  testWidgets('RiderLoginScreen sends OTP and verifies test code', (WidgetTester tester) async {
    final mockAuthRepo = MockAuthRepository();
    UserModel? authenticatedUser;

    await tester.pumpWidget(MaterialApp(
      home: RiderLoginScreen(
        authRepo: mockAuthRepo,
        onAuthSuccess: (u) => authenticatedUser = u,
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('SEND OTP ➔'), findsOneWidget);

    // Tap SEND OTP
    await tester.tap(find.text('SEND OTP ➔'));
    await tester.pumpAndSettle();

    expect(find.text('VERIFY & PROCEED ➔'), findsOneWidget);
    expect(find.text('123456'), findsAtLeastNWidgets(1));

    // Tap VERIFY & PROCEED
    await tester.tap(find.text('VERIFY & PROCEED ➔'));
    await tester.pumpAndSettle();

    expect(authenticatedUser, isNotNull);
    expect(authenticatedUser!.role, equals(UserRole.rider));
  });

  testWidgets('RiderOnboardingWizard renders 5 steps and completes submission', (WidgetTester tester) async {
    final mockRiderRepo = MockRiderRepository();
    final testUser = UserModel(
      uid: 'rider_test_1',
      phone: '+919876543210',
      role: UserRole.rider,
      name: 'Rohan Sharma',
      createdAt: DateTime(2026, 1, 1),
    );

    RiderModel? submittedRider;

    await tester.pumpWidget(MaterialApp(
      home: RiderOnboardingWizard(
        user: testUser,
        riderRepo: mockRiderRepo,
        onSubmitted: (r) => submittedRider = r,
      ),
    ));

    await tester.pumpAndSettle();

    // Step 1: Personal Details
    expect(find.text('STEP 1: PERSONAL DETAILS'), findsOneWidget);
    await tester.tap(find.text('CONTINUE ➔'));
    await tester.pumpAndSettle();

    // Step 2: Vehicle Selection
    expect(find.text('STEP 2: VEHICLE SELECTION & REGISTRATION'), findsOneWidget);
    expect(find.text('Bike'), findsOneWidget);
    expect(find.text('EV Scooter'), findsOneWidget);
    await tester.tap(find.text('EV Scooter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('CONTINUE ➔'));
    await tester.pumpAndSettle();

    // Step 3: Driving License & Government ID
    expect(find.text('STEP 3: DRIVING LICENSE & GOVERNMENT ID'), findsOneWidget);
    await tester.tap(find.text('CONTINUE ➔'));
    await tester.pumpAndSettle();

    // Step 4: Bank Account Details
    expect(find.text('STEP 4: BANK ACCOUNT & PAYOUT DETAILS'), findsOneWidget);
    await tester.tap(find.text('CONTINUE ➔'));
    await tester.pumpAndSettle();

    // Step 5: Summary & Agreement
    expect(find.text('STEP 5: REVIEW KYC SUMMARY'), findsOneWidget);
    expect(find.text('SUBMIT KYC APPLICATION ➔'), findsOneWidget);

    // Accept agreement checkbox
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SUBMIT KYC APPLICATION ➔'));
    await tester.pumpAndSettle();

    expect(submittedRider, isNotNull);
    expect(submittedRider!.vehicleType, equals('EV Scooter'));
    expect(submittedRider!.status, equals(RiderStatus.pendingKyc));
  });

  testWidgets('RiderStatusScreen displays pending review and rejected feedback', (WidgetTester tester) async {
    final mockRiderRepo = MockRiderRepository();
    const pendingRider = RiderModel(
      uid: 'rider_test_2',
      name: 'Rohan Sharma',
      phone: '+919876543210',
      vehicleType: 'Bike',
      vehicleNumber: 'KA-05-EJ-1234',
      licenseNumber: 'KA0520180012345',
      status: RiderStatus.pendingKyc,
      currentLat: 12.9716,
      currentLng: 77.5946,
    );

    bool resubmitCalled = false;
    bool approvedProceedCalled = false;

    await tester.pumpWidget(MaterialApp(
      home: RiderStatusScreen(
        rider: pendingRider,
        riderRepo: mockRiderRepo,
        onApprovedProceed: () => approvedProceedCalled = true,
        onResubmit: () => resubmitCalled = true,
        onLogout: () {},
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Application Under Review ⏳'), findsOneWidget);
    expect(find.text('Estimated SLA: 24 - 48 Hours'), findsOneWidget);
    expect(find.text('APPROVE'), findsOneWidget);
    expect(find.text('REJECT'), findsOneWidget);

    // Test rejection simulation
    await tester.tap(find.text('REJECT'));
    await tester.pumpAndSettle();

    expect(find.text('Action Required on KYC ⚠️'), findsOneWidget);
    expect(find.text('ADMIN COMPLIANCE REMARKS:'), findsOneWidget);
    expect(find.text('EDIT & RESUBMIT KYC ➔'), findsOneWidget);

    // Test resubmit trigger
    await tester.tap(find.text('EDIT & RESUBMIT KYC ➔'));
    await tester.pumpAndSettle();
    expect(resubmitCalled, isTrue);

    // Pump approved state
    const approvedRider = RiderModel(
      uid: 'rider_test_2',
      name: 'Rohan Sharma',
      phone: '+919876543210',
      vehicleType: 'Bike',
      vehicleNumber: 'KA-05-EJ-1234',
      licenseNumber: 'KA0520180012345',
      status: RiderStatus.approved,
      currentLat: 12.9716,
      currentLng: 77.5946,
    );

    await tester.pumpWidget(MaterialApp(
      home: RiderStatusScreen(
        rider: approvedRider,
        riderRepo: mockRiderRepo,
        onApprovedProceed: () => approvedProceedCalled = true,
        onResubmit: () {},
        onLogout: () {},
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Application Approved! 🎉'), findsOneWidget);
    expect(find.text('GO TO DELIVERY DASHBOARD ➔'), findsOneWidget);

    await tester.tap(find.text('GO TO DELIVERY DASHBOARD ➔'));
    await tester.pumpAndSettle();
    expect(approvedProceedCalled, isTrue);
  });

  testWidgets('RiderDashboardScreen renders duty switch, tabs and profile KYC', (WidgetTester tester) async {
    const activeRider = RiderModel(
      uid: 'rider_1',
      name: 'Rajesh Kumar',
      phone: '+919876543210',
      vehicleType: 'Bike',
      vehicleNumber: 'KA-05-EJ-1234',
      vehicleModel: 'Hero Splendor Plus',
      licenseNumber: 'KA0520180012345',
      bankAccountNumber: '918273645019',
      bankIfscCode: 'HDFC0001234',
      bankName: 'HDFC Bank',
      status: RiderStatus.approved,
      isOnline: true,
      currentLat: 12.9716,
      currentLng: 77.5946,
    );

    await tester.pumpWidget(const MaterialApp(
      home: RiderDashboardScreen(
        rider: activeRider,
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Rajesh Kumar'), findsOneWidget);
    expect(find.text('DUTY STATUS: ONLINE'), findsOneWidget);

    // Switch to Earnings tab
    await tester.tap(find.text('Earnings'));
    await tester.pumpAndSettle();

    expect(find.text('TOTAL RIDER EARNINGS'), findsOneWidget);
    expect(find.text('DAILY SHIFT INCENTIVE TARGET 🎯'), findsOneWidget);
    expect(find.text('EARNINGS BREAKDOWN'), findsOneWidget);

    // Switch to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('RIDER PROFILE & DOCUMENTS'), findsOneWidget);
    expect(find.text('VEHICLE DETAILS:'), findsOneWidget);
    expect(find.text('DRIVING LICENSE:'), findsOneWidget);
    expect(find.text('KYC Completed • 100% Active Partner'), findsOneWidget);
  });

  testWidgets('LocationPermissionDialog renders foreground and background rationale', (WidgetTester tester) async {
    bool grantCalled = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LocationPermissionDialog(
          permissionType: LocationPermissionType.background,
          onGrant: () => grantCalled = true,
          onDeny: () {},
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Allow All-The-Time Location?'), findsOneWidget);
    expect(find.text('Continuous Tracking with Screen Off'), findsOneWidget);
    expect(find.text('ALLOW ALL THE TIME'), findsOneWidget);

    await tester.tap(find.text('ALLOW ALL THE TIME'));
    await tester.pumpAndSettle();
    expect(grantCalled, isTrue);
  });

  testWidgets('DutyToggleBar opens pre-shift safety modal and confirms online state', (WidgetTester tester) async {
    bool toggledState = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DutyToggleBar(
          isOnline: false,
          onToggleOnline: (v) => toggledState = v,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('DUTY STATUS: OFFLINE'), findsOneWidget);

    // Tap switch to open pre-shift safety modal
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('Pre-Shift Safety Check 🛡️'), findsOneWidget);
    expect(find.text('Safety Helmet & Riding Gear Worn'), findsOneWidget);
    expect(find.text('CONFIRM & GO ONLINE ➔'), findsOneWidget);

    await tester.tap(find.text('CONFIRM & GO ONLINE ➔'));
    await tester.pumpAndSettle();

    expect(toggledState, isTrue);
  });

  testWidgets('AvailabilitySettingsScreen allows configuring heartbeat interval and safeguards', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: AvailabilitySettingsScreen(),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Availability & GPS Settings'), findsOneWidget);
    expect(find.text('LOCATION HEARTBEAT & GPS PING INTERVAL'), findsOneWidget);
    expect(find.text('10 s (Default)'), findsOneWidget);
    expect(find.text('5 s'), findsOneWidget);
    expect(find.text('30 s'), findsOneWidget);
    expect(find.text('Low-Battery Auto-Offline Guard'), findsOneWidget);

    // Switch interval to 5s
    await tester.tap(find.text('5 s'));
    await tester.pumpAndSettle();

    // Scroll down to see diagnostic card
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();

    expect(find.text('LIVE GPS TELEMETRY DIAGNOSTICS'), findsOneWidget);
    expect(find.text('Heartbeat Interval: 5s (Server configured)'), findsOneWidget);
  });

  testWidgets('IncomingJobAlertDialog renders 45s timer, payout and accepts job', (WidgetTester tester) async {
    final mockOrder = OrderModel(
      id: 'ORD_JOB_101',
      customerId: 'cust_1',
      customerName: 'Priya Sharma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction Biryani',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'i1',
            restaurantId: 'rest_1',
            categoryId: 'biryani',
            name: 'Chicken Dum Biryani',
            description: 'Spicy',
            priceMinor: 32000,
            isVeg: false,
          ),
          quantity: 2,
        ),
      ],
      subtotalMinor: 64000,
      discountMinor: 0,
      deliveryFeeMinor: 4000,
      taxMinor: 3200,
      grandTotalMinor: 71200,
      commissionMinor: 9600,
      riderEarningMinor: 4800,
      status: OrderStatus.readyForPickup,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(
        id: 'addr_1',
        userId: 'cust_1',
        label: 'Home',
        lat: 12.9716,
        lng: 77.5946,
        formattedAddress: 'Indiranagar 100ft Road, Bengaluru',
      ),
      createdAt: DateTime.now(),
    );

    bool acceptCalled = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: IncomingJobAlertDialog(
          order: mockOrder,
          onAccept: () => acceptCalled = true,
          onReject: () {},
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('NEW DELIVERY JOB'), findsOneWidget);
    expect(find.text('GUARANTEED TRIP PAYOUT'), findsOneWidget);
    expect(find.text('Spice Junction Biryani'), findsOneWidget);
    expect(find.text('ACCEPT JOB (₹48) ➔'), findsOneWidget);

    await tester.tap(find.text('ACCEPT JOB (₹48) ➔'));
    await tester.pumpAndSettle();

    expect(acceptCalled, isTrue);
  });

  testWidgets('CodCollectionDialog requires checkbox confirmation', (WidgetTester tester) async {
    bool collectedCalled = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CodCollectionDialog(
          amountMinor: 56000,
          customerName: 'Priya Sharma',
          onCollected: () => collectedCalled = true,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Collect Cash On Delivery'), findsOneWidget);
    expect(find.text('TOTAL CASH TO COLLECT'), findsOneWidget);
    expect(find.text('CONFIRM CASH COLLECTED ➔'), findsOneWidget);

    // Tap confirm before checkbox (should be disabled)
    await tester.tap(find.text('CONFIRM CASH COLLECTED ➔'));
    await tester.pumpAndSettle();
    expect(collectedCalled, isFalse);

    // Tap checkbox
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.tap(find.text('CONFIRM CASH COLLECTED ➔'));
    await tester.pumpAndSettle();
    expect(collectedCalled, isTrue);
  });

  testWidgets('ProofOfDeliveryDialog verifies 4-digit OTP', (WidgetTester tester) async {
    bool deliveryConfirmed = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ProofOfDeliveryDialog(
          customerName: 'Priya Sharma',
          onDeliveryConfirmed: () => deliveryConfirmed = true,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Proof of Delivery Verification'), findsOneWidget);
    expect(find.text('VERIFY OTP & COMPLETE DELIVERY ➔'), findsOneWidget);

    await tester.tap(find.text('VERIFY OTP & COMPLETE DELIVERY ➔'));
    await tester.pumpAndSettle();
    expect(deliveryConfirmed, isTrue);
  });

  testWidgets('ActiveDeliveryScreen advances through all 4 delivery stages', (WidgetTester tester) async {
    final mockOrderRepo = MockOrderRepository();
    final createRes = await mockOrderRepo.createOrder(
      restaurantId: 'rest_1',
      items: const [
        CartItemModel(
          item: MenuItemModel(
            id: 'i1',
            restaurantId: 'rest_1',
            categoryId: 'biryani',
            name: 'Chicken Dum Biryani',
            description: 'Spicy',
            priceMinor: 32000,
            isVeg: false,
          ),
          quantity: 2,
        ),
      ],
      deliveryAddress: const AddressModel(
        id: 'addr_1',
        userId: 'cust_1',
        label: 'Home',
        lat: 12.9716,
        lng: 77.5946,
        formattedAddress: 'Indiranagar 100ft Road, Bengaluru',
      ),
      customerName: 'Priya Sharma',
      customerPhone: '+919876543210',
    );
    final testOrder = createRes.successOrNull!;
    await mockOrderRepo.updateOrderStatus(orderId: testOrder.id, newStatus: OrderStatus.accepted);
    await mockOrderRepo.updateOrderStatus(orderId: testOrder.id, newStatus: OrderStatus.preparing);
    await mockOrderRepo.updateOrderStatus(orderId: testOrder.id, newStatus: OrderStatus.readyForPickup);
    await mockOrderRepo.updateOrderStatus(orderId: testOrder.id, newStatus: OrderStatus.riderAssigned);

    final readyOrder = OrderModel(
      id: testOrder.id,
      customerId: testOrder.customerId,
      customerName: testOrder.customerName,
      customerPhone: testOrder.customerPhone,
      restaurantId: testOrder.restaurantId,
      restaurantName: testOrder.restaurantName,
      items: testOrder.items,
      subtotalMinor: testOrder.subtotalMinor,
      discountMinor: testOrder.discountMinor,
      deliveryFeeMinor: testOrder.deliveryFeeMinor,
      taxMinor: testOrder.taxMinor,
      grandTotalMinor: testOrder.grandTotalMinor,
      commissionMinor: testOrder.commissionMinor,
      riderEarningMinor: testOrder.riderEarningMinor,
      status: OrderStatus.riderAssigned,
      paymentStatus: testOrder.paymentStatus,
      paymentMethod: testOrder.paymentMethod,
      deliveryAddress: testOrder.deliveryAddress,
      createdAt: testOrder.createdAt,
    );

    bool tripCompleted = false;

    await tester.pumpWidget(MaterialApp(
      home: ActiveDeliveryScreen(
        order: readyOrder,
        orderRepo: mockOrderRepo,
        onOrderUpdated: (o) {},
        onTripCompleted: () => tripCompleted = true,
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('To Kitchen'), findsOneWidget);
    expect(find.text('Pickup'), findsOneWidget);
    expect(find.text('On Route'), findsOneWidget);
    expect(find.text('ARRIVED AT RESTAURANT ➔'), findsOneWidget);

    // Advance Stage 0 -> Stage 1
    await tester.tap(find.text('ARRIVED AT RESTAURANT ➔'));
    await tester.pumpAndSettle();

    expect(find.text('CONFIRM ITEMS PICKED UP ➔'), findsOneWidget);

    // Advance Stage 1 -> Stage 2
    await tester.tap(find.text('CONFIRM ITEMS PICKED UP ➔'));
    await tester.pumpAndSettle();

    expect(find.text('CONFIRM CUSTOMER DELIVERY ➔'), findsOneWidget);

    // Complete delivery with OTP modal
    await tester.tap(find.text('CONFIRM CUSTOMER DELIVERY ➔'));
    await tester.pumpAndSettle();

    expect(find.text('VERIFY OTP & COMPLETE DELIVERY ➔'), findsOneWidget);
    await tester.tap(find.text('VERIFY OTP & COMPLETE DELIVERY ➔'));
    await tester.pumpAndSettle();

    expect(tripCompleted, isTrue);
  });

  testWidgets('RiderEarningsScreen renders date filter chips, metrics and milestone target', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: RiderEarningsScreen(),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This Week'), findsOneWidget);
    expect(find.text('TOTAL RIDER EARNINGS'), findsOneWidget);
    expect(find.text('DAILY SHIFT INCENTIVE TARGET 🎯'), findsOneWidget);
    expect(find.text('Base Delivery Pay'), findsOneWidget);
    expect(find.text('Distance Payout'), findsOneWidget);
    expect(find.text('Surge & Bonus'), findsOneWidget);

    // Switch date filter to This Week
    await tester.tap(find.text('This Week'));
    await tester.pumpAndSettle();

    expect(find.text('34 Trips Delivered'), findsOneWidget);
    expect(find.text('ACHIEVED! +₹150'), findsOneWidget);
  });

  testWidgets('PayoutSettlementSlipDialog renders bank transfer details and UTR', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PayoutSettlementSlipDialog(
          transferDate: DateTime(2026, 8, 24),
          utrNumber: 'HDFCR5202608240098124',
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Bank Settlement Statement'), findsOneWidget);
    expect(find.text('PAID TO BANK ✅'), findsOneWidget);
    expect(find.text('NET SETTLED AMOUNT:'), findsOneWidget);
    expect(find.text('BANK TRANSFER DETAILS'), findsOneWidget);
    expect(find.text('HDFCR5202608240098124'), findsOneWidget);
    expect(find.text('PDF SLIP'), findsOneWidget);
    expect(find.text('CSV REPORT'), findsOneWidget);
  });
}
