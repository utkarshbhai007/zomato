import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/restaurant_detail_screen.dart';
import 'screens/cart_checkout_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/support_chat_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/profile_setup_screen.dart';
import 'screens/auth/location_permission_dialog.dart';

void main() {
  runApp(const CustomerApp());
}

enum AppFlowState {
  splash,
  onboarding,
  login,
  profileSetup,
  authenticated,
}

class CustomerApp extends StatefulWidget {
  const CustomerApp({super.key});

  @override
  State<CustomerApp> createState() => _CustomerAppState();
}

class _CustomerAppState extends State<CustomerApp> {
  final AuthRepository _authRepo = FirestoreAuthRepository();
  AppFlowState _flowState = AppFlowState.splash;
  UserModel? _currentUser;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PriBite Food Delivery',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: _buildCurrentFlowWidget(),
    );
  }

  Widget _buildCurrentFlowWidget() {
    switch (_flowState) {
      case AppFlowState.splash:
        return SplashScreen(
          authRepo: _authRepo,
          onNavigateToOnboarding: () => setState(() => _flowState = AppFlowState.onboarding),
          onNavigateToLogin: () => setState(() => _flowState = AppFlowState.login),
          onNavigateToHome: (user) {
            setState(() {
              _currentUser = user;
              _flowState = AppFlowState.authenticated;
            });
          },
        );

      case AppFlowState.onboarding:
        return OnboardingScreen(
          onFinish: () => setState(() => _flowState = AppFlowState.login),
        );

      case AppFlowState.login:
        return LoginScreen(
          authRepo: _authRepo,
          onLoginSuccess: (user, isNewUser) {
            setState(() => _currentUser = user);
            if (isNewUser) {
              setState(() => _flowState = AppFlowState.profileSetup);
            } else {
              _promptLocationAndProceed();
            }
          },
        );

      case AppFlowState.profileSetup:
        return ProfileSetupScreen(
          user: _currentUser ?? UserModel(
            uid: 'user_${DateTime.now().millisecondsSinceEpoch}',
            role: UserRole.customer,
            name: '',
            phone: '+919876543210',
            createdAt: DateTime.now(),
          ),
          authRepo: _authRepo,
          onProfileComplete: (updatedUser) {
            setState(() => _currentUser = updatedUser);
            _promptLocationAndProceed();
          },
        );

      case AppFlowState.authenticated:
        return MainNavigationWrapper(
          currentUser: _currentUser ?? UserModel(
            uid: 'user_demo',
            role: UserRole.customer,
            name: 'Rahul Sharma',
            phone: '+919876543210',
            email: 'rahul.sharma@example.com',
            createdAt: DateTime.now(),
          ),
          authRepo: _authRepo,
          onLogout: () {
            setState(() {
              _currentUser = null;
              _flowState = AppFlowState.login;
            });
          },
        );
    }
  }

  void _promptLocationAndProceed() {
    setState(() => _flowState = AppFlowState.authenticated);
  }
}

class MainNavigationWrapper extends StatefulWidget {
  final UserModel currentUser;
  final AuthRepository authRepo;
  final VoidCallback onLogout;

  const MainNavigationWrapper({
    super.key,
    required this.currentUser,
    required this.authRepo,
    required this.onLogout,
  });

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;
  final RestaurantRepository _restaurantRepo = FirestoreRestaurantRepository();
  final OrderRepository _orderRepo = FirestoreOrderRepository();
  StreamSubscription<List<OrderModel>>? _orderSub;

  bool _isSearching = false;
  bool _isCheckingOut = false;
  String? _checkoutCouponCode;
  int _checkoutDiscountMinor = 0;
  RestaurantModel? _selectedRestaurant;
  final List<CartItemModel> _cartItems = [];
  OrderModel? _activeOrder;

  @override
  void initState() {
    super.initState();
    _orderSub = _orderRepo.streamAllOrders().listen((allOrders) {
      if (mounted && _activeOrder != null) {
        final match = allOrders.firstWhere(
          (o) => o.id == _activeOrder!.id,
          orElse: () => _activeOrder!,
        );
        if (match.status != _activeOrder!.status) {
          setState(() => _activeOrder = match);
        }
      }
    });

    // Show location explanation modal on first entry inside Material context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        LocationPermissionDialog.show(
          context,
          onAllowLocation: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('📍 Location enabled: Showing restaurants near Indiranagar, Bengaluru')),
            );
          },
          onManualAddress: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Manual location selected.')),
            );
          },
        );
      }
    });
  }

  @override
  void dispose() {
    _orderSub?.cancel();
    (_restaurantRepo as dynamic)?.dispose?.call();
    (_orderRepo as dynamic)?.dispose?.call();
    super.dispose();
  }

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

  void _onRemoveFromCart(String itemId) {
    setState(() {
      final index = _cartItems.indexWhere((i) => i.item.id == itemId);
      if (index >= 0) {
        if (_cartItems[index].quantity > 1) {
          final existing = _cartItems[index];
          _cartItems[index] = CartItemModel(
            item: existing.item,
            quantity: existing.quantity - 1,
            selectedAddOns: existing.selectedAddOns,
          );
        } else {
          _cartItems.removeAt(index);
        }
      }
    });
  }

  void _onUpdateCartQuantity(String itemId, int newQuantity) {
    setState(() {
      final index = _cartItems.indexWhere((i) => i.item.id == itemId);
      if (index >= 0) {
        if (newQuantity <= 0) {
          _cartItems.removeAt(index);
        } else {
          final existing = _cartItems[index];
          _cartItems[index] = CartItemModel(
            item: existing.item,
            quantity: newQuantity,
            selectedAddOns: existing.selectedAddOns,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Home & Restaurant Discovery or Search
          _isSearching
              ? SearchScreen(
                  restaurantRepo: _restaurantRepo,
                  onBack: () => setState(() => _isSearching = false),
                  onSelectRestaurant: (restaurant) {
                    setState(() {
                      _isSearching = false;
                      _selectedRestaurant = restaurant;
                    });
                  },
                  onAddToCart: (cartItem) {
                    _onAddToCart(cartItem);
                  },
                )
              : (_selectedRestaurant == null
                  ? HomeScreen(
                      restaurantRepo: _restaurantRepo,
                      lastOrder: _activeOrder,
                      onOpenSearch: () => setState(() => _isSearching = true),
                      onReorder: (order) {
                        setState(() {
                          _cartItems.clear();
                          _cartItems.addAll(order.items);
                          _currentIndex = 1;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Items from previous order added to cart!')),
                        );
                      },
                      onSelectRestaurant: (restaurant) {
                        setState(() => _selectedRestaurant = restaurant);
                      },
                    )
                  : RestaurantDetailScreen(
                      restaurant: _selectedRestaurant!,
                      onAddToCart: _onAddToCart,
                      onRemoveFromCart: _onRemoveFromCart,
                      currentCartItems: _cartItems,
                      cartTotalMinor: _cartItems.fold<int>(0, (s, i) => s + i.itemTotalMinor),
                      cartItemCount: _cartItems.fold(0, (s, i) => s + i.quantity),
                      onBack: () => setState(() => _selectedRestaurant = null),
                      onViewCart: () {
                        setState(() => _currentIndex = 1);
                      },
                    )),

          // Tab 1: Cart & Checkout
          _isCheckingOut
              ? CheckoutScreen(
                  items: _cartItems,
                  restaurant: _selectedRestaurant,
                  appliedCouponCode: _checkoutCouponCode,
                  appliedDiscountMinor: _checkoutDiscountMinor,
                  onBack: () => setState(() => _isCheckingOut = false),
                  onOrderSuccess: (order) {
                    setState(() {
                      _activeOrder = order;
                      _cartItems.clear();
                      _isCheckingOut = false;
                      _currentIndex = 2; // Jump to tracking tab
                    });
                  },
                )
              : CartCheckoutScreen(
                  items: _cartItems,
                  restaurant: _selectedRestaurant,
                  onUpdateQuantity: _onUpdateCartQuantity,
                  onRemoveItem: _onRemoveFromCart,
                  onClearCart: () => setState(() => _cartItems.clear()),
                  onBrowseMenu: () => setState(() => _currentIndex = 0),
                  onProceedToCheckout: (couponCode, discountMinor) {
                    setState(() {
                      _checkoutCouponCode = couponCode;
                      _checkoutDiscountMinor = discountMinor;
                      _isCheckingOut = true;
                    });
                  },
                  onOrderPlaced: (order) {
                    setState(() {
                      _activeOrder = order;
                      _cartItems.clear();
                      _isCheckingOut = false;
                      _currentIndex = 2; // Jump to tracking tab
                    });
                  },
                ),

          // Tab 2: Live Tracking
          _activeOrder == null
              ? const EmptyStateWidget(
                  title: 'No Active Order',
                  description: 'Place an order to track live preparation and delivery status!',
                  icon: Icons.delivery_dining,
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

          // Tab 4: Profile, Reorders & Support
          ProfileScreen(
            user: widget.currentUser,
            authRepo: widget.authRepo,
            lastOrder: _activeOrder,
            onLogout: widget.onLogout,
            onOpenWallet: () => setState(() => _currentIndex = 3),
            onTrackOrder: (order) => setState(() {
              _activeOrder = order;
              _currentIndex = 2;
            }),
            onOpenSupport: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const Scaffold(
                body: CustomerSupportChatScreen(),
              )));
            },
            onReorder: (order) {
              setState(() {
                _cartItems.clear();
                _cartItems.addAll(order.items);
                _currentIndex = 1;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Items from previous order added to cart!')),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            if (index == 0) {
              _selectedRestaurant = null;
            }
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.delivery_dining), label: 'Track'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
