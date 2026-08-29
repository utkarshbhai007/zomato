import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'models/web_cart_model.dart';
import 'screens/home/components/web_header.dart';
import 'screens/home/components/promo_banner_carousel.dart';
import 'screens/home/components/category_browser.dart';
import 'screens/restaurant/restaurant_detail_screen.dart';
import 'screens/checkout/web_checkout_modal.dart';
import 'screens/tracking/web_order_tracking_modal.dart';
import 'screens/account/web_account_modal.dart';
import 'screens/legal/web_legal_pages_modal.dart';

void main() {
  runApp(const CustomerWebPlatform());
}

class CustomerWebPlatform extends StatelessWidget {
  final RestaurantRepository? restaurantRepository;

  const CustomerWebPlatform({super.key, this.restaurantRepository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PriBite - Food Delivery Marketplace',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: CustomerWebMainLayout(restaurantRepository: restaurantRepository),
    );
  }
}

class CustomerWebMainLayout extends StatefulWidget {
  final RestaurantRepository? restaurantRepository;

  const CustomerWebMainLayout({super.key, this.restaurantRepository});

  @override
  State<CustomerWebMainLayout> createState() => _CustomerWebMainLayoutState();
}

class _CustomerWebMainLayoutState extends State<CustomerWebMainLayout> {
  late final RestaurantRepository _restaurantRepo;
  final WebCartModel _cart = WebCartModel();

  List<RestaurantModel> _restaurants = [];
  bool _isLoading = true;
  String _currentLocation = 'Indiranagar 100ft Road, Bengaluru';
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _filterRating4Plus = false;
  bool _filterPureVeg = false;

  RestaurantModel? _selectedRestaurant;
  OrderModel? _activeLiveOrder;

  @override
  void initState() {
    super.initState();
    _restaurantRepo = widget.restaurantRepository ?? MockRestaurantRepository();
    _loadRestaurants();
  }

  Future<void> _loadRestaurants() async {
    final res = await _restaurantRepo.getNearbyRestaurants(
      lat: 12.9716,
      lng: 77.5946,
      cuisineFilter: _selectedCategory == 'All' || _selectedCategory == 'Pure Veg' ? null : _selectedCategory,
    );
    if (res.isSuccess) {
      setState(() {
        _restaurants = res.successOrNull!;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _openCheckout() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty. Add dishes to checkout!')),
      );
      return;
    }

    WebCheckoutModal.show(
      context,
      cart: _cart,
      deliveryAddress: _currentLocation,
      onAddressChanged: (addr) => setState(() => _currentLocation = addr),
      onOrderPlaced: (cart, method, address) {
        final newOrder = OrderModel(
          id: 'ORD_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
          customerId: 'user_web_01',
          customerName: 'Utkarsh Anand',
          customerPhone: '+919876543210',
          restaurantId: cart.restaurantId ?? 'rest_01',
          restaurantName: cart.restaurantName ?? 'Spice Junction Biryani',
          items: cart.items
              .map((i) => CartItemModel(
                    item: i.item,
                    quantity: i.quantity,
                  ))
              .toList(),
          subtotalMinor: cart.subtotalMinor,
          discountMinor: cart.discountMinor,
          deliveryFeeMinor: cart.deliveryFeeMinor,
          taxMinor: cart.gstTaxMinor,
          grandTotalMinor: cart.grandTotalMinor,
          commissionMinor: (cart.grandTotalMinor * 0.15).round(),
          riderEarningMinor: 6500,
          status: OrderStatus.placed,
          paymentStatus: PaymentStatus.paid,
          paymentMethod: method == 'COD' ? PaymentMethod.cod : PaymentMethod.razorpay,
          deliveryAddress: AddressModel(
            id: 'addr_1',
            userId: 'user_web_01',
            label: 'Current Delivery',
            formattedAddress: address,
            lat: 12.97,
            lng: 77.59,
          ),
          createdAt: DateTime.now(),
        );

        setState(() {
          _activeLiveOrder = newOrder;
          _cart.clear();
        });

        _openOrderTracking(newOrder);
      },
    );
  }

  void _openOrderTracking(OrderModel order) {
    WebOrderTrackingModal.show(
      context,
      order: order,
      onCancelOrder: () {
        setState(() => _activeLiveOrder = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order #${order.id} has been cancelled.')),
        );
      },
    );
  }

  void _openAccount() {
    WebAccountModal.show(
      context,
      onReorder: (pastOrder) {
        setState(() {
          _activeLiveOrder = pastOrder;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Re-ordered #${pastOrder.id} successfully!')),
        );
      },
    );
  }

  void _openLegal([int tabIndex = 0]) {
    WebLegalPagesModal.show(context, initialTabIndex: tabIndex);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _restaurants.where((r) {
      if (_searchQuery.isNotEmpty && !r.name.toLowerCase().contains(_searchQuery.toLowerCase()) && !r.cuisines.any((c) => c.toLowerCase().contains(_searchQuery.toLowerCase()))) {
        return false;
      }
      if (_filterRating4Plus && r.rating < 4.0) return false;
      if (_selectedCategory == 'Pure Veg' || _filterPureVeg) {
        if (!r.cuisines.contains('Pure Veg') && !r.name.toLowerCase().contains('veg') && !r.cuisines.contains('South Indian')) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          // Sticky Responsive Web Header
          WebHeader(
            currentLocation: _currentLocation,
            onLocationChanged: (loc) => setState(() => _currentLocation = loc),
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            cart: _cart,
            onOpenCart: _openCheckout,
            onOpenAccount: _openAccount,
            onOpenLegal: () => _openLegal(0),
            onLogoTapped: () => setState(() => _selectedRestaurant = null),
          ),

          // Main Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1300),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: _selectedRestaurant != null
                      ? RestaurantDetailScreen(
                          restaurant: _selectedRestaurant!,
                          cart: _cart,
                          onAddItem: (item) {
                            setState(() => _cart.addItem(item, _selectedRestaurant!.id, _selectedRestaurant!.name));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Added "${item.name}" to cart!'), duration: const Duration(milliseconds: 1000)),
                            );
                          },
                          onRemoveItem: (id) => setState(() => _cart.removeItem(id)),
                          onOpenCart: _openCheckout,
                          onBack: () => setState(() => _selectedRestaurant = null),
                        )
                      : _buildHomeDiscovery(filtered),
                ),
              ),
            ),
          ),
        ],
      ),
      // Floating Live Order Bar (if an active order is being tracked)
      bottomNavigationBar: _activeLiveOrder != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: AppColors.primary,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.delivery_dining, color: Colors.white, size: 24),
                      const SizedBox(width: 10),
                      Text(
                        'Live Order #${_activeLiveOrder!.id} • On The Way',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
                    onPressed: () => _openOrderTracking(_activeLiveOrder!),
                    child: const Text('TRACK ORDER ➔', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildHomeDiscovery(List<RestaurantModel> filtered) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Promotional Carousel
        PromoBannerCarousel(
          onBannerSelected: (cuisine) {
            setState(() => _selectedCategory = cuisine);
            _loadRestaurants();
          },
        ),
        const SizedBox(height: 28),

        // 2. Category Browser
        CategoryBrowser(
          selectedCategory: _selectedCategory,
          onCategorySelected: (cat) {
            setState(() => _selectedCategory = cat);
            _loadRestaurants();
          },
        ),
        const SizedBox(height: 28),

        // 3. Quick Filter & Sort Chips Bar
        Row(
          children: [
            Text(
              '${filtered.length} RESTAURANTS DELIVERING TO YOU',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            const Spacer(),
            FilterChip(
              avatar: const Icon(Icons.star, color: Colors.amber, size: 14),
              label: const Text('Rating 4.0+', style: TextStyle(fontSize: 11)),
              selected: _filterRating4Plus,
              onSelected: (val) => setState(() => _filterRating4Plus = val),
            ),
            const SizedBox(width: 8),
            FilterChip(
              avatar: const Icon(Icons.eco, color: AppColors.vegGreen, size: 14),
              label: const Text('Pure Veg', style: TextStyle(fontSize: 11)),
              selected: _filterPureVeg,
              onSelected: (val) => setState(() => _filterPureVeg = val),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Restaurant Grid Cards
        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (filtered.isEmpty)
          const EmptyStateWidget(
            title: 'No Restaurants Found',
            description: 'Try adjusting your search filters or delivery location.',
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 1100 ? 3 : (MediaQuery.of(context).size.width > 700 ? 2 : 1),
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              childAspectRatio: 0.96,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final r = filtered[index];
              return RestaurantCard(
                restaurant: r,
                onTap: () => setState(() => _selectedRestaurant = r),
              );
            },
          ),

        const SizedBox(height: 48),
        const Divider(),
        const SizedBox(height: 20),

        // SEO Footer Links & Legal Bar
        Center(
          child: Column(
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _buildFooterLink('Terms of Service', () => _openLegal(0)),
                  _buildFooterLink('Privacy Policy', () => _openLegal(1)),
                  _buildFooterLink('Refund & Cancellation', () => _openLegal(2)),
                  _buildFooterLink('Contact Support', () => _openLegal(3)),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                '© 2026 PriBite Food Marketplace Platform • Built with Flutter Web & Firebase REST Engine',
                style: TextStyle(color: Colors.grey, fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooterLink(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, decoration: TextDecoration.underline),
      ),
    );
  }
}
