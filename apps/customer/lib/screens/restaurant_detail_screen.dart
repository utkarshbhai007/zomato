import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  final Function(CartItemModel) onAddToCart;
  final Function(String itemId)? onRemoveFromCart;
  final VoidCallback onViewCart;
  final int cartItemCount;
  final int cartTotalMinor;
  final List<CartItemModel> currentCartItems;
  final VoidCallback? onBack;

  const RestaurantDetailScreen({
    super.key,
    required this.restaurant,
    required this.onAddToCart,
    this.onRemoveFromCart,
    required this.onViewCart,
    required this.cartItemCount,
    this.cartTotalMinor = 0,
    this.currentCartItems = const [],
    this.onBack,
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  final RestaurantRepository _restaurantRepo = FirestoreRestaurantRepository();
  StreamSubscription<List<MenuItemModel>>? _menuSub;
  List<MenuItemModel> _menuItems = [];
  bool _isLoading = true;
  bool _isFavorite = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _vegOnlyFilter = false;

  // Mock Reviews for Restaurant
  final List<Map<String, dynamic>> _customerReviews = [
    {
      'name': 'Priya S.',
      'rating': 5.0,
      'date': '2 days ago',
      'comment': 'The Chicken Dum Biryani was sensational! Piping hot delivery and super authentic spices.',
      'avatar': '👩',
    },
    {
      'name': 'Arjun K.',
      'rating': 4.5,
      'date': '1 week ago',
      'comment': 'Great portion size and the garlic butter naan was soft and fresh. Highly recommended!',
      'avatar': '👨',
    },
    {
      'name': 'Neha M.',
      'rating': 5.0,
      'date': '2 weeks ago',
      'comment': 'Best biryani in town. Loved the mint chutney and extra salan provided.',
      'avatar': '👩‍🦰',
    },
  ];

  final List<Map<String, String>> _restaurantOffers = [
    {
      'title': '50% OFF UP TO ₹100',
      'code': 'WELCOME50',
      'sub': 'Valid on orders above ₹199',
    },
    {
      'title': 'FLAT ₹100 OFF',
      'code': 'PRIBITE100',
      'sub': 'Valid on orders above ₹349',
    },
    {
      'title': 'FREE DESSERT',
      'code': 'SWEETTREAT',
      'sub': 'Free Gulab Jamun above ₹299',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
    _menuSub = _restaurantRepo.streamRestaurantMenuItems(widget.restaurant.id).listen((items) {
      if (mounted && items.isNotEmpty) {
        setState(() {
          _menuItems = items;
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _menuSub?.cancel();
    super.dispose();
  }

  Future<void> _loadMenuItems() async {
    final res = await _restaurantRepo.getRestaurantMenuItems(widget.restaurant.id);
    if (mounted) {
      setState(() {
        if (res.isSuccess && res.successOrNull!.isNotEmpty) {
          _menuItems = res.successOrNull!;
        }
        _isLoading = false;
      });
    }
  }

  int _getItemQuantityInCart(String itemId) {
    final match = widget.currentCartItems.where((i) => i.item.id == itemId);
    if (match.isEmpty) return 0;
    return match.fold(0, (sum, i) => sum + i.quantity);
  }

  void _showAddOnsModal(MenuItemModel item) {
    final List<AddOnOption> availableAddOns = [
      const AddOnOption(id: 'add_1', name: 'Extra Cheese / Paneer', priceMinor: 4000),
      const AddOnOption(id: 'add_2', name: 'Garlic Butter Dip & Chutney', priceMinor: 2500),
      const AddOnOption(id: 'add_3', name: 'Thums Up / Coke (300ml)', priceMinor: 4500),
      const AddOnOption(id: 'add_4', name: 'Spicy Masala Seasoning', priceMinor: 2000),
      const AddOnOption(id: 'add_5', name: 'Gulab Jamun (2 Pcs)', priceMinor: 5000),
    ];

    final List<AddOnOption> selected = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final totalMinor = item.priceMinor + selected.fold<int>(0, (sum, a) => sum + a.priceMinor);
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 14,
                                color: item.isVeg ? AppColors.vegGreen : AppColors.nonVegRed,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Customize "${item.name}"',
                                  style: AppTypography.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Text(CurrencyFormatter.formatMinor(item.priceMinor), style: AppTypography.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text('SELECT ADD-ONS & SIDES', style: AppTypography.bodySmall),
                const SizedBox(height: 8),
                ...availableAddOns.map((addOn) {
                  final isChecked = selected.any((a) => a.id == addOn.id);
                  return CheckboxListTile(
                    value: isChecked,
                    contentPadding: EdgeInsets.zero,
                    title: Text(addOn.name, style: AppTypography.bodyMedium),
                    subtitle: Text('+ ${CurrencyFormatter.formatMinor(addOn.priceMinor)}',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.primary)),
                    onChanged: (val) {
                      setSheetState(() {
                        if (val == true) {
                          selected.add(addOn);
                        } else {
                          selected.removeWhere((a) => a.id == addOn.id);
                        }
                      });
                    },
                  );
                }),
                const SizedBox(height: 16),
                AppButton(
                  text: 'ADD TO CART • ${CurrencyFormatter.formatMinor(totalMinor)}',
                  onPressed: () {
                    widget.onAddToCart(CartItemModel(
                      item: item,
                      quantity: 1,
                      selectedAddOns: selected,
                    ));
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Added "${item.name}" with customizations to cart!')),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAboutSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('About Restaurant', style: AppTypography.titleMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.restaurant, color: AppColors.primary),
              title: Text(widget.restaurant.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(widget.restaurant.cuisines.join(' • ')),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on, color: AppColors.primary),
              title: const Text('Outlet Address', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(widget.restaurant.address),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time, color: AppColors.primary),
              title: const Text('Operating Hours', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${widget.restaurant.openingTime} to ${widget.restaurant.closingTime} (Daily)'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.verified_user, color: AppColors.vegGreen),
              title: const Text('FSSAI Food Safety License', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Lic. No: ${widget.restaurant.fssaiLicense}'),
            ),
            if (widget.restaurant.gstNumber != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.receipt, color: AppColors.textSecondary),
                title: const Text('GST Registration', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(widget.restaurant.gstNumber!),
              ),
          ],
        ),
      ),
    );
  }

  void _showReviewsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('Customer Reviews', style: AppTypography.titleMedium),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.successGreen,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Text('${widget.restaurant.rating.toStringAsFixed(1)} ★',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            ..._customerReviews.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(r['avatar'] as String, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(r['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.successGreen,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('${r['rating']} ★',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(r['comment'] as String, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                      const SizedBox(height: 4),
                      Text(r['date'] as String, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...{..._menuItems.map((i) => i.categoryId)}];

    final filteredItems = _menuItems.where((i) {
      final matchesCat = _selectedCategory == 'All' || i.categoryId == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty || i.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesVeg = !_vegOnlyFilter || i.isVeg;
      return matchesCat && matchesSearch && matchesVeg;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // Hero Cover App Bar with Logo, Back, Share, and Favorite
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            leading: widget.onBack != null
                ? IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: widget.onBack,
                  )
                : null,
            actions: [
              IconButton(
                icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorite ? Colors.red : Colors.white),
                onPressed: () {
                  setState(() => _isFavorite = !_isFavorite);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_isFavorite
                          ? 'Added "${widget.restaurant.name}" to Favorites ❤️'
                          : 'Removed from Favorites'),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Sharing restaurant link: pribite.com/r/${widget.restaurant.id}')),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: AppColors.primaryDark,
                    child: widget.restaurant.bannerUrl != null
                        ? Image.network(widget.restaurant.bannerUrl!, fit: BoxFit.cover)
                        : const Icon(Icons.restaurant, size: 64, color: Colors.white30),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black.withOpacity(0.6), Colors.transparent, Colors.black.withOpacity(0.7)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6),
                            ],
                          ),
                          child: ClipOval(
                            child: widget.restaurant.logoUrl != null
                                ? Image.network(widget.restaurant.logoUrl!, fit: BoxFit.cover)
                                : const Icon(Icons.restaurant, color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.restaurant.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                              ),
                            ),
                            Text(
                              widget.restaurant.cuisines.join(' • '),
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Restaurant Info & Status Card
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating, Reviews & About Links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: _showReviewsSheet,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.successGreen,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    widget.restaurant.rating.toStringAsFixed(1),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(Icons.star, size: 12, color: Colors.white),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${widget.restaurant.reviewCount > 0 ? widget.restaurant.reviewCount : 420}+ Ratings ➔',
                              style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _showAboutSheet,
                        child: const Row(
                          children: [
                            Icon(Icons.info_outline, size: 16, color: AppColors.primary),
                            SizedBox(width: 4),
                            Text('About Info', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Distance, Time & Delivery Fee Row
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      const Text('25-30 mins', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(width: 12),
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      const Text('1.8 km', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(width: 12),
                      const Icon(Icons.delivery_dining, size: 16, color: AppColors.vegGreen),
                      const SizedBox(width: 4),
                      const Text('Free Delivery above ₹199', style: TextStyle(fontSize: 12, color: AppColors.vegGreen, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Operating Hours & Open State
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: widget.restaurant.isOpen ? AppColors.vegGreen.withOpacity(0.12) : AppColors.nonVegRed.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.restaurant.isOpen ? 'OPEN NOW' : 'CLOSED',
                          style: TextStyle(
                            color: widget.restaurant.isOpen ? AppColors.vegGreen : AppColors.nonVegRed,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Operating Hours: ${widget.restaurant.openingTime} - ${widget.restaurant.closingTime}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Restaurant Promo Offers Carousel Strip
                  SizedBox(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _restaurantOffers.length,
                      itemBuilder: (context, index) {
                        final off = _restaurantOffers[index];
                        return GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Coupon code "${off['code']}" copied!')),
                            );
                          },
                          child: Container(
                            width: 220,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8F5),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.orange.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.local_offer, color: Colors.deepOrange, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(off['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.deepOrange)),
                                      Text(off['sub']!, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 24),

                  // Search in Menu & Pure Veg Filter Row
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextField(
                            onChanged: (val) => setState(() => _searchQuery = val),
                            decoration: const InputDecoration(
                              hintText: 'Search dishes in menu...',
                              hintStyle: TextStyle(fontSize: 12),
                              prefixIcon: Icon(Icons.search, size: 18),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Veg Only 🌱', style: TextStyle(fontSize: 11)),
                        selected: _vegOnlyFilter,
                        selectedColor: AppColors.primaryLight,
                        onSelected: (val) => setState(() => _vegOnlyFilter = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat.replaceAll('cat_', '').toUpperCase(), style: const TextStyle(fontSize: 11)),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) => setState(() => _selectedCategory = cat),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('RECOMMENDED & MENU ITEMS (${filteredItems.length})', style: AppTypography.bodySmall),
                ],
              ),
            ),
          ),

          // Menu Items List
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            )
          else if (filteredItems.isEmpty)
            const SliverFillRemaining(
              child: EmptyStateWidget(
                title: 'No Dishes Found',
                description: 'Try a different search query or category filter.',
                icon: Icons.fastfood_outlined,
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = filteredItems[index];
                  final inCartQty = _getItemQuantityInCart(item.id);

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    elevation: 0.5,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Veg / Non-Veg Icon
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              border: Border.all(color: item.isVeg ? AppColors.vegGreen : AppColors.nonVegRed, width: 1.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              Icons.circle,
                              size: 10,
                              color: item.isVeg ? AppColors.vegGreen : AppColors.nonVegRed,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Item Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.name,
                                        style: AppTypography.titleMedium.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    if (item.isBestseller)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'BESTSELLER',
                                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primary),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.formatMinor(item.priceMinor),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                                ),
                                if (item.description.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    item.description,
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Action: Stepper or Add Button
                          if (!item.isAvailable)
                            const Text('Out of Stock',
                                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 11))
                          else if (inCartQty > 0)
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.primary),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 16, color: AppColors.primary),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                    onPressed: () {
                                      widget.onRemoveFromCart?.call(item.id);
                                    },
                                  ),
                                  Text('$inCartQty',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                    onPressed: () => _showAddOnsModal(item),
                                  ),
                                ],
                              ),
                            )
                          else
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.primary),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => _showAddOnsModal(item),
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('+ ADD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text('Customisable', style: TextStyle(fontSize: 8, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: filteredItems.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),

      // Bottom Sticky Cart Bar
      bottomNavigationBar: widget.cartItemCount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, -2)),
                ],
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${widget.cartItemCount} ${widget.cartItemCount == 1 ? "ITEM" : "ITEMS"} IN CART',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        if (widget.cartTotalMinor > 0)
                          Text(
                            CurrencyFormatter.formatMinor(widget.cartTotalMinor),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: widget.onViewCart,
                      child: const Row(
                        children: [
                          Text('VIEW CART', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
