import 'package:flutter/material.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'screens/home_screen.dart';
import 'screens/restaurant_detail_screen.dart';
import 'screens/cart_checkout_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/support_chat_screen.dart';

void main() {
  runApp(const CustomerApp());
}

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery Customer App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const MainNavigationWrapper(),
    );
  }
}

class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;
  final RestaurantRepository _restaurantRepo = MockRestaurantRepository();
  final OrderRepository _orderRepo = MockOrderRepository();

  RestaurantModel? _selectedRestaurant;
  final List<CartItemModel> _cartItems = [];
  OrderModel? _activeOrder;

  void _onAddToCart(CartItemModel item) {
    setState(() {
      final index = _cartItems.indexWhere((i) => i.item.id == item.item.id);
      if (index >= 0) {
        final existing = _cartItems[index];
        _cartItems[index] = CartItemModel(
          item: existing.item,
          quantity: existing.quantity + item.quantity,
          selectedAddOns: existing.selectedAddOns,
        );
      } else {
        _cartItems.add(item);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Home & Restaurant Discovery
          _selectedRestaurant == null
              ? HomeScreen(
                  restaurantRepo: _restaurantRepo,
                  onSelectRestaurant: (restaurant) {
                    setState(() => _selectedRestaurant = restaurant);
                  },
                )
              : RestaurantDetailScreen(
                  restaurant: _selectedRestaurant!,
                  onAddToCart: _onAddToCart,
                  cartItemCount: _cartItems.fold(0, (s, i) => s + i.quantity),
                  onViewCart: () {
                    setState(() => _currentIndex = 1);
                  },
                ),

          // Tab 1: Cart & Checkout
          CartCheckoutScreen(
            items: _cartItems,
            onOrderPlaced: (order) {
              setState(() {
                _activeOrder = order;
                _cartItems.clear();
                _currentIndex = 2; // Jump to tracking tab
              });
            },
          ),

          // Tab 2: Live Tracking
          _activeOrder == null
              ? const EmptyStateWidget(
                  title: 'No Active Order',
                  description: 'Place an order to track live preparation and delivery status!',
                )
              : OrderTrackingScreen(
                  order: _activeOrder!,
                  onSimulateNextState: (nextStatus) async {
                    final res = await _orderRepo.updateOrderStatus(
                      orderId: _activeOrder!.id,
                      newStatus: nextStatus,
                    );
                    if (res.isSuccess) {
                      setState(() {
                        _activeOrder = OrderModel(
                          id: _activeOrder!.id,
                          customerId: _activeOrder!.customerId,
                          customerName: _activeOrder!.customerName,
                          customerPhone: _activeOrder!.customerPhone,
                          restaurantId: _activeOrder!.restaurantId,
                          restaurantName: _activeOrder!.restaurantName,
                          riderId: _activeOrder!.riderId,
                          riderName: _activeOrder!.riderName,
                          riderPhone: _activeOrder!.riderPhone,
                          items: _activeOrder!.items,
                          subtotalMinor: _activeOrder!.subtotalMinor,
                          discountMinor: _activeOrder!.discountMinor,
                          deliveryFeeMinor: _activeOrder!.deliveryFeeMinor,
                          taxMinor: _activeOrder!.taxMinor,
                          grandTotalMinor: _activeOrder!.grandTotalMinor,
                          commissionMinor: _activeOrder!.commissionMinor,
                          riderEarningMinor: _activeOrder!.riderEarningMinor,
                          status: nextStatus,
                          paymentStatus: _activeOrder!.paymentStatus,
                          paymentMethod: _activeOrder!.paymentMethod,
                          deliveryAddress: _activeOrder!.deliveryAddress,
                          deliveryInstructions: _activeOrder!.deliveryInstructions,
                          createdAt: _activeOrder!.createdAt,
                          razorpayOrderId: _activeOrder!.razorpayOrderId,
                        );
                      });
                    }
                  },
                ),

          // Tab 3: Customer Wallet
          const CustomerWalletScreen(),

          // Tab 4: Live Support Chat
          const CustomerSupportChatScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.primary,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            if (index == 0) _selectedRestaurant = null;
          });
        },
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(
            icon: Badge(
              label: Text(_cartItems.length.toString()),
              isLabelVisible: _cartItems.isNotEmpty,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.delivery_dining), label: 'Track Order'),
          const BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Wallet'),
          const BottomNavigationBarItem(icon: Icon(Icons.support_agent), label: 'Support'),
        ],
      ),
    );
  }
}
