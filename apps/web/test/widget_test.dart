import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'package:customer_web/main.dart';
import 'package:customer_web/models/web_cart_model.dart';
import 'package:customer_web/screens/home/components/web_header.dart';
import 'package:customer_web/screens/home/components/promo_banner_carousel.dart';
import 'package:customer_web/screens/home/components/category_browser.dart';
import 'package:customer_web/screens/restaurant/restaurant_detail_screen.dart';
import 'package:customer_web/screens/checkout/web_checkout_modal.dart';
import 'package:customer_web/screens/tracking/web_order_tracking_modal.dart';
import 'package:customer_web/screens/account/web_account_modal.dart';
import 'package:customer_web/screens/legal/web_legal_pages_modal.dart';

class TestWebRestaurantRepository implements RestaurantRepository {
  final RestaurantRepository _inner = MockRestaurantRepository();

  @override
  Future<Result<List<RestaurantModel>, AppException>> getNearbyRestaurants({
    required double lat,
    required double lng,
    String? searchQuery,
    String? cuisineFilter,
    bool? isVegOnly,
  }) async {
    return const Success([
      RestaurantModel(
        id: 'rest_1',
        ownerId: 'owner_1',
        name: 'Spice Junction Biryani & Curry',
        description: 'Authentic Hyderabadi Biryani & Kebabs',
        cuisines: ['Biryani', 'North Indian'],
        lat: 12.9716,
        lng: 77.5946,
        address: '100 Feet Road, Indiranagar, Bengaluru',
        status: RestaurantStatus.approved,
        openingTime: '08:00',
        closingTime: '23:30',
        rating: 4.6,
        fssaiLicense: '11223344556677',
      ),
    ]);
  }

  @override
  Future<Result<RestaurantModel, AppException>> getRestaurantById(String id) => _inner.getRestaurantById(id);
  @override
  Future<Result<void, AppException>> createOrUpdateRestaurant(RestaurantModel restaurant) => _inner.createOrUpdateRestaurant(restaurant);
  @override
  Future<Result<RestaurantModel, AppException>> submitRestaurantOnboarding(RestaurantModel restaurant) => _inner.submitRestaurantOnboarding(restaurant);
  @override
  Future<Result<RestaurantModel?, AppException>> getOwnerRestaurant(String ownerId) => _inner.getOwnerRestaurant(ownerId);
  @override
  Future<Result<void, AppException>> updateRestaurantStatus(String restaurantId, RestaurantStatus newStatus, {String? adminRemarks}) => _inner.updateRestaurantStatus(restaurantId, newStatus, adminRemarks: adminRemarks);
  @override
  Future<Result<List<MenuItemModel>, AppException>> getRestaurantMenuItems(String restaurantId) => _inner.getRestaurantMenuItems(restaurantId);
  @override
  Future<Result<MenuItemModel, AppException>> addMenuItem(MenuItemModel item) => _inner.addMenuItem(item);
  @override
  Future<Result<void, AppException>> updateMenuItem(MenuItemModel item) => _inner.updateMenuItem(item);
  @override
  Future<Result<void, AppException>> deleteMenuItem(String itemId) => _inner.deleteMenuItem(itemId);
  @override
  Future<Result<void, AppException>> bulkUpdateAvailability(String restaurantId, {String? categoryId, required bool isAvailable}) => _inner.bulkUpdateAvailability(restaurantId, categoryId: categoryId, isAvailable: isAvailable);
  @override
  Future<Result<List<CategoryModel>, AppException>> getCategories(String restaurantId) => _inner.getCategories(restaurantId);
  @override
  Future<Result<CategoryModel, AppException>> addCategory(CategoryModel category) => _inner.addCategory(category);
  @override
  Future<Result<void, AppException>> updateCategory(CategoryModel category) => _inner.updateCategory(category);
  @override
  Future<Result<void, AppException>> deleteCategory(String categoryId) => _inner.deleteCategory(categoryId);
  @override
  Future<Result<List<MenuItemModel>, AppException>> searchDishes(String query) => _inner.searchDishes(query);
  @override
  Stream<List<MenuItemModel>> streamRestaurantMenuItems(String restaurantId) => _inner.streamRestaurantMenuItems(restaurantId);
}

void main() {
  testWidgets('Customer web platform boots up, renders web header and discovery feed', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(CustomerWebPlatform(restaurantRepository: TestWebRestaurantRepository()));
    await tester.pumpAndSettle();

    expect(find.byType(CustomerWebPlatform), findsOneWidget);
    expect(find.byType(PriBiteBrandLogo), findsOneWidget);
    expect(find.text('Indiranagar 100ft Road, Bengaluru'), findsOneWidget);
    expect(find.text('Royal Biryani Feast Festival'), findsOneWidget);
    expect(find.text('WHAT\'S ON YOUR MIND?'), findsOneWidget);
    expect(find.textContaining('Spice Junction Biryani'), findsWidgets);
  });

  testWidgets('WebHeader renders location picker, search bar, cart indicator and opens modals', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    String selectedLoc = 'Indiranagar 100ft Road, Bengaluru';
    String query = '';
    bool cartOpened = false;
    bool accountOpened = false;
    bool legalOpened = false;

    final cart = WebCartModel();

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WebHeader(
          currentLocation: selectedLoc,
          onLocationChanged: (loc) => selectedLoc = loc,
          searchQuery: query,
          onSearchChanged: (q) => query = q,
          cart: cart,
          onOpenCart: () => cartOpened = true,
          onOpenAccount: () => accountOpened = true,
          onOpenLegal: () => legalOpened = true,
          onLogoTapped: () {},
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.byType(PriBiteBrandLogo), findsOneWidget);
    expect(find.text('Indiranagar 100ft Road, Bengaluru'), findsOneWidget);

    // Open location picker
    await tester.tap(find.text('Indiranagar 100ft Road, Bengaluru'));
    await tester.pumpAndSettle();

    expect(find.text('Select Delivery Location'), findsOneWidget);
    expect(find.text('Koramangala 4th Block, Bengaluru'), findsOneWidget);

    await tester.tap(find.text('Koramangala 4th Block, Bengaluru'));
    await tester.pumpAndSettle();
    expect(selectedLoc, equals('Koramangala 4th Block, Bengaluru'));

    // Open Cart
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(cartOpened, isTrue);

    // Open Account
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(accountOpened, isTrue);

    // Open Legal
    await tester.tap(find.text('Help & Info'));
    await tester.pumpAndSettle();
    expect(legalOpened, isTrue);
  });

  testWidgets('PromoBannerCarousel copies coupon code and triggers category filter', (WidgetTester tester) async {
    String? selectedTarget;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PromoBannerCarousel(
          onBannerSelected: (target) => selectedTarget = target,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Royal Biryani Feast Festival'), findsOneWidget);
    expect(find.text('WELCOME50'), findsOneWidget);

    // Copy coupon
    await tester.tap(find.text('WELCOME50'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Coupon code "WELCOME50" copied to clipboard!'), findsOneWidget);

    // Explore offers
    await tester.tap(find.text('EXPLORE OFFERS ➔'));
    await tester.pumpAndSettle();
    expect(selectedTarget, equals('Biryani'));
  });

  testWidgets('CategoryBrowser filters restaurant list by cuisine', (WidgetTester tester) async {
    String selected = 'All';

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (ctx, setState) => CategoryBrowser(
            selectedCategory: selected,
            onCategorySelected: (cat) => setState(() => selected = cat),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('WHAT\'S ON YOUR MIND?'), findsOneWidget);
    expect(find.text('Biryani'), findsOneWidget);
    expect(find.text('Pizzas'), findsOneWidget);
    expect(find.text('Burgers'), findsOneWidget);

    // Tap Biryani
    await tester.tap(find.text('Biryani'));
    await tester.pumpAndSettle();

    expect(selected, equals('Biryani'));
  });

  testWidgets('RestaurantDetailScreen displays menu items, veg filter and adds dish to cart', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const restaurant = RestaurantModel(
      id: 'rest_1',
      ownerId: 'own_1',
      name: 'Spice Junction Biryani & Curry',
      description: 'Authentic Hyderabadi Dum Biryani & Kebabs',
      cuisines: ['Biryani', 'North Indian', 'Mughlai'],
      lat: 12.9716,
      lng: 77.5946,
      address: '100ft Road, Indiranagar, Bengaluru',
      status: RestaurantStatus.approved,
      openingTime: '09:00',
      closingTime: '23:00',
      rating: 4.8,
      fssaiLicense: '11223344556677',
    );

    final cart = WebCartModel();
    bool backTapped = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (ctx, setState) => SingleChildScrollView(
            child: RestaurantDetailScreen(
              restaurant: restaurant,
              cart: cart,
              onAddItem: (item) => setState(() => cart.addItem(item, restaurant.id, restaurant.name)),
              onRemoveItem: (id) => setState(() => cart.removeItem(id)),
              onOpenCart: () {},
              onBack: () => backTapped = true,
            ),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Spice Junction Biryani & Curry'), findsOneWidget);
    expect(find.text('Back to Restaurants'), findsOneWidget);
    expect(find.text('Special Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('Paneer Tikka Biryani'), findsOneWidget);

    // Add first item to cart
    await tester.tap(find.text('ADD +').first);
    await tester.pumpAndSettle();

    expect(cart.itemCount, equals(1));
    expect(cart.items.first.item.name, equals('Special Chicken Dum Biryani'));

    // Back to restaurants
    await tester.tap(find.text('Back to Restaurants'));
    await tester.pumpAndSettle();
    expect(backTapped, isTrue);
  });

  testWidgets('WebCheckoutModal applies coupon code, calculates bill breakdown and places order', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cart = WebCartModel(
      restaurantId: 'rest_01',
      restaurantName: 'Spice Junction Biryani',
      items: [
        WebCartItem(
          item: const MenuItemModel(
            id: 'm1',
            restaurantId: 'rest_01',
            categoryId: 'Biryani',
            name: 'Hyderabadi Chicken Dum Biryani',
            description: 'Served with mirchi ka salan and raita',
            priceMinor: 32000,
            isVeg: false,
          ),
          quantity: 2,
        ),
      ],
    );

    bool orderPlaced = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              WebCheckoutModal.show(
                ctx,
                cart: cart,
                deliveryAddress: 'Indiranagar 100ft Road, Bengaluru',
                onAddressChanged: (_) {},
                onOrderPlaced: (c, method, addr) => orderPlaced = true,
              );
            },
            child: const Text('OPEN CHECKOUT'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN CHECKOUT'));
    await tester.pumpAndSettle();

    expect(find.text('Review & Checkout'), findsOneWidget);
    expect(find.text('2x Hyderabadi Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('Razorpay Online (UPI, Cards, Netbanking)'), findsOneWidget);
    expect(find.text('TO PAY'), findsOneWidget);

    // Apply Coupon WELCOME50
    await tester.enterText(find.byType(TextField).last, 'WELCOME50');
    await tester.tap(find.text('APPLY'));
    await tester.pumpAndSettle();

    expect(cart.discountMinor, greaterThan(0));

    // Place Order
    await tester.tap(find.textContaining('PLACE ORDER'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(orderPlaced, isTrue);
  });

  testWidgets('WebOrderTrackingModal displays 4-stage pipeline, ETA, delivery OTP and courier telematics', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final order = OrderModel(
      id: 'ORD_TEST_99',
      customerId: 'user_01',
      customerName: 'Utkarsh Anand',
      customerPhone: '+919876543210',
      restaurantId: 'rest_01',
      restaurantName: 'Spice Junction Biryani',
      items: const [
        CartItemModel(
          item: MenuItemModel(id: 'm1', restaurantId: 'rest_01', categoryId: 'Biryani', name: 'Hyderabadi Chicken Dum Biryani', description: 'Freshly cooked', priceMinor: 32000, isVeg: false),
          quantity: 2,
        ),
      ],
      subtotalMinor: 64000,
      discountMinor: 0,
      deliveryFeeMinor: 3500,
      taxMinor: 3200,
      grandTotalMinor: 71200,
      commissionMinor: 10680,
      riderEarningMinor: 6500,
      status: OrderStatus.placed,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(id: 'a1', userId: 'user_01', label: 'Home', formattedAddress: 'Indiranagar 100ft Road, Bengaluru', lat: 12.97, lng: 77.59),
      createdAt: DateTime.now(),
    );

    bool cancelled = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              WebOrderTrackingModal.show(
                ctx,
                order: order,
                onCancelOrder: () => cancelled = true,
              );
            },
            child: const Text('OPEN TRACKING'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN TRACKING'));
    await tester.pumpAndSettle();

    expect(find.text('Order #ORD_TEST_99'), findsOneWidget);
    expect(find.text('4291'), findsOneWidget);
    expect(find.text('Order Confirmed & Placed'), findsOneWidget);
    expect(find.text('Rohan Sharma (Courier Partner)'), findsOneWidget);

    // Simulate next stage
    await tester.tap(find.text('SIMULATE NEXT STAGE ➔'));
    await tester.pumpAndSettle();

    // Cancel order
    await tester.tap(find.text('CANCEL ORDER'));
    await tester.pumpAndSettle();

    expect(cancelled, isTrue);
  });

  testWidgets('WebAccountModal renders profile, past orders and reorders', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    OrderModel? reordered;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              WebAccountModal.show(
                ctx,
                onReorder: (o) => reordered = o,
              );
            },
            child: const Text('OPEN ACCOUNT'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN ACCOUNT'));
    await tester.pumpAndSettle();

    expect(find.text('Utkarsh Anand'), findsOneWidget);
    expect(find.text('#ORD_4891'), findsOneWidget);
    expect(find.text('REORDER ➔'), findsWidgets);

    // Switch to Saved Addresses
    await tester.tap(find.text('Saved Addresses'));
    await tester.pumpAndSettle();

    expect(find.text('Home (Default)'), findsOneWidget);

    // Switch to Wallet
    await tester.tap(find.text('Wallet & Payments'));
    await tester.pumpAndSettle();

    expect(find.text('₹ 2,500.00'), findsOneWidget);

    // Switch back and Reorder
    await tester.tap(find.text('Past Orders'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('REORDER ➔').first);
    await tester.pumpAndSettle();

    expect(reordered, isNotNull);
  });

  testWidgets('WebLegalPagesModal displays Terms, Privacy, Refund and Contact info', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => WebLegalPagesModal.show(ctx),
            child: const Text('OPEN LEGAL'),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN LEGAL'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Terms & Conditions'), findsOneWidget);

    // Switch to Privacy Policy
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Privacy Policy'), findsWidgets);

    // Switch to Refund Policy
    await tester.tap(find.text('Refund & Cancellation'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Refund & Cancellation'), findsWidgets);

    // Switch to Contact
    await tester.ensureVisible(find.text('Contact & Support'));
    await tester.tap(find.text('Contact & Support'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Customer Support'), findsWidgets);
  });
}
