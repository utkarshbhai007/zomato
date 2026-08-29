import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class HomeScreen extends StatefulWidget {
  final RestaurantRepository restaurantRepo;
  final Function(RestaurantModel) onSelectRestaurant;
  final Function(OrderModel)? onReorder;
  final OrderModel? lastOrder;
  final VoidCallback? onOpenSearch;

  const HomeScreen({
    super.key,
    required this.restaurantRepo,
    required this.onSelectRestaurant,
    this.onReorder,
    this.lastOrder,
    this.onOpenSearch,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<RestaurantModel> _restaurants = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  bool _filterRating4Plus = false;
  bool _filterVegOnly = false;
  bool _filterFastDelivery = false;
  String _sortBy = 'relevance';
  String _searchQuery = '';
  String _currentAddress = 'Flat 402, Green Glen, Bellandur, Bengaluru';

  final List<Map<String, dynamic>> _foodCategories = [
    {'name': 'All', 'icon': Icons.restaurant_menu, 'emoji': '🍽️'},
    {'name': 'Biryani', 'icon': Icons.rice_bowl, 'emoji': '🍗'},
    {'name': 'North Indian', 'icon': Icons.soup_kitchen, 'emoji': '🍛'},
    {'name': 'South Indian', 'icon': Icons.dinner_dining, 'emoji': '🥞'},
    {'name': 'Pizza', 'icon': Icons.local_pizza, 'emoji': '🍕'},
    {'name': 'Burgers', 'icon': Icons.lunch_dining, 'emoji': '🍔'},
    {'name': 'Desserts', 'icon': Icons.cake, 'emoji': '🍰'},
    {'name': 'Pure Veg', 'icon': Icons.eco, 'emoji': '🌱'},
  ];

  final List<Map<String, String>> _banners = [
    {
      'title': 'FLAT 50% OFF',
      'subtitle': 'Use Code WELCOME50 on your first order',
      'code': 'WELCOME50',
      'color': '0xFFE23744',
    },
    {
      'title': 'BIRYANI FESTIVAL 🍗',
      'subtitle': 'Free Gulab Jamun on orders above ₹299',
      'code': 'BIRYANI99',
      'color': '0xFF1C1C1C',
    },
    {
      'title': 'LIGHTNING DELIVERY ⚡',
      'subtitle': 'Hot & fresh food delivered under 25 mins',
      'code': 'FLASH25',
      'color': '0xFF28A745',
    },
  ];

  final List<Map<String, String>> _coupons = [
    {
      'code': 'WELCOME50',
      'discount': '50% OFF',
      'detail': 'Up to ₹100 • Min order ₹200',
    },
    {
      'code': 'PRIBITE100',
      'discount': 'FLAT ₹100 OFF',
      'detail': 'On orders above ₹300',
    },
    {
      'code': 'FESTIVE20',
      'discount': '20% OFF',
      'detail': 'Max discount ₹150',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final result = await widget.restaurantRepo.getNearbyRestaurants(
      lat: 12.9716,
      lng: 77.5946,
      cuisineFilter: _selectedCategory == 'All' || _selectedCategory == 'Pure Veg' ? null : _selectedCategory,
      isVegOnly: _selectedCategory == 'Pure Veg' || _filterVegOnly ? true : null,
    );
    if (result.isSuccess) {
      List<RestaurantModel> list = result.successOrNull!;

      if (_filterRating4Plus) {
        list = list.where((r) => r.rating >= 4.0).toList();
      }
      if (_searchQuery.isNotEmpty) {
        list = list.where((r) =>
            r.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            r.cuisines.any((c) => c.toLowerCase().contains(_searchQuery.toLowerCase()))).toList();
      }
      if (_sortBy == 'rating') {
        list.sort((a, b) => b.rating.compareTo(a.rating));
      }

      setState(() {
        _restaurants = list;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _switchAddressDialog() {
    final List<String> addresses = [
      'Flat 402, Green Glen, Bellandur, Bengaluru',
      'Office: RMZ Ecospace, Outer Ring Road, Bengaluru',
      'Parents: 12th Main, Indiranagar, Bengaluru',
    ];

    final newAddrController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Select Delivery Location', style: AppTypography.titleMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Divider(height: 16),
            ...addresses.map((addr) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on, color: AppColors.primary),
                  title: Text(addr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: _currentAddress == addr ? const Icon(Icons.check_circle, color: AppColors.vegGreen) : null,
                  onTap: () {
                    setState(() => _currentAddress = addr);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Delivery location updated to: $addr')),
                    );
                  },
                )),
            const SizedBox(height: 12),
            TextField(
              controller: newAddrController,
              decoration: InputDecoration(
                hintText: 'Enter new delivery address...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_location_alt, color: AppColors.primary),
                  onPressed: () {
                    if (newAddrController.text.trim().isNotEmpty) {
                      final added = newAddrController.text.trim();
                      setState(() => _currentAddress = added);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('New delivery location set: $added')),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topRated = _restaurants.where((r) => r.rating >= 4.5).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // Sliver Header with Delivery Address
            SliverAppBar(
              floating: true,
              pinned: false,
              backgroundColor: Colors.white,
              elevation: 1,
              toolbarHeight: 65,
              title: GestureDetector(
                onTap: _switchAddressDialog,
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'DELIVER TO HOME',
                                style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                              ),
                              Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.primary),
                            ],
                          ),
                          Text(
                            _currentAddress,
                            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: const Badge(
                    label: Text('2'),
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 24),
                  ),
                  onPressed: () async {
                    final notifRepo = MockNotificationRepository();
                    final res = await notifRepo.getUserNotifications('user_demo');
                    if (context.mounted && res.isSuccess) {
                      NotificationCenterSheet.show(
                        context,
                        notifications: res.successOrNull!,
                        onMarkAsRead: (id) => notifRepo.markAsRead(id),
                        onMarkAllAsRead: () => notifRepo.markAllAsRead('user_demo'),
                        onClearAll: () => notifRepo.clearNotifications('user_demo'),
                      );
                    }
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),

            // Main Scrollable Body
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live Search Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: GestureDetector(
                      onTap: widget.onOpenSearch,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: TextField(
                          onTap: widget.onOpenSearch,
                          readOnly: widget.onOpenSearch != null,
                          onChanged: (val) {
                            setState(() => _searchQuery = val);
                            _loadData();
                          },
                          decoration: InputDecoration(
                            hintText: 'Search "Biryani", "Pizza", or restaurant...',
                            prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      setState(() => _searchQuery = '');
                                      _loadData();
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Promotional Banners Carousel
                  SizedBox(
                    height: 155,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      scrollDirection: Axis.horizontal,
                      itemCount: _banners.length,
                      itemBuilder: (context, index) {
                        final b = _banners[index];
                        return GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Coupon code "${b['code']}" copied! Apply at checkout.')),
                            );
                          },
                          child: Container(
                            width: 280,
                            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(int.parse(b['color']!)), Color(int.parse(b['color']!)).withOpacity(0.8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  b['title']!,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  b['subtitle']!,
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'CODE: ${b['code']}',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick Reorder Section if available
                  if (widget.lastOrder != null && widget.onReorder != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('RECENTLY ORDERED', style: AppTypography.bodySmall),
                          TextButton(
                            onPressed: () => widget.onReorder!(widget.lastOrder!),
                            child: const Text('REORDER AGAIN ➔', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.receipt_long, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.lastOrder!.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text(
                                  '${widget.lastOrder!.items.map((i) => "${i.quantity}x ${i.item.name}").join(", ")} • ${CurrencyFormatter.formatMinor(widget.lastOrder!.grandTotalMinor)}',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Food / Category Chips Horizontal Scroll
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('WHAT\'S ON YOUR MIND?', style: AppTypography.bodySmall),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 88,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      scrollDirection: Axis.horizontal,
                      itemCount: _foodCategories.length,
                      itemBuilder: (context, index) {
                        final cat = _foodCategories[index];
                        final isSelected = _selectedCategory == cat['name'];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = cat['name'] as String;
                              if (_selectedCategory == 'Pure Veg') {
                                _filterVegOnly = true;
                              }
                            });
                            _loadData();
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected ? AppColors.primary : Colors.white,
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                      width: isSelected ? 2 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2)),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      cat['emoji'] as String,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  cat['name'] as String,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Filter & Sorting Chips Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('Rating 4.0+ ⭐'),
                          selected: _filterRating4Plus,
                          selectedColor: AppColors.primaryLight,
                          onSelected: (val) {
                            setState(() => _filterRating4Plus = val);
                            _loadData();
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Pure Veg 🌱'),
                          selected: _filterVegOnly,
                          selectedColor: AppColors.primaryLight,
                          onSelected: (val) {
                            setState(() => _filterVegOnly = val);
                            _loadData();
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Fast (< 30m) ⚡'),
                          selected: _filterFastDelivery,
                          selectedColor: AppColors.primaryLight,
                          onSelected: (val) {
                            setState(() => _filterFastDelivery = val);
                            _loadData();
                          },
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.sort, size: 16, color: AppColors.primary),
                          label: Text(_sortBy == 'rating' ? 'Sorted by Rating' : 'Sort by Relevance'),
                          onPressed: () {
                            setState(() {
                              _sortBy = _sortBy == 'relevance' ? 'rating' : 'relevance';
                            });
                            _loadData();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Curated Section: Top-Rated & Popular Brands
                  if (topRated.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('TOP RATED RESTAURANTS', style: AppTypography.titleMedium),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: topRated.length,
                        itemBuilder: (context, index) {
                          final r = topRated[index];
                          return RestaurantCard(
                            restaurant: r,
                            isHorizontalCompact: true,
                            onTap: () => widget.onSelectRestaurant(r),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Offers & Coupons Strip
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('TOP OFFERS & DEALS 🏷️', style: AppTypography.bodySmall),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 72,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      scrollDirection: Axis.horizontal,
                      itemCount: _coupons.length,
                      itemBuilder: (context, index) {
                        final c = _coupons[index];
                        return Container(
                          width: 220,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.orange.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      c['discount']!,
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange, fontSize: 12),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(c['code']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(c['detail']!, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Nearby Restaurants Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ALL RESTAURANTS (${_restaurants.length})', style: AppTypography.titleMedium),
                        Text('Near You', style: AppTypography.bodySmall.copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // Restaurant Cards List or Skeleton Loading
            if (_isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const SkeletonRestaurantCard(),
                    childCount: 3,
                  ),
                ),
              )
            else if (_restaurants.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateWidget(
                  title: 'No Restaurants Found',
                  description: 'We couldn\'t find any restaurants matching "$_searchQuery" or the selected filters.',
                  actionButton: AppButton(
                    text: 'RESET ALL FILTERS',
                    width: 180,
                    onPressed: () {
                      setState(() {
                        _selectedCategory = 'All';
                        _searchQuery = '';
                        _filterRating4Plus = false;
                        _filterVegOnly = false;
                        _filterFastDelivery = false;
                      });
                      _loadData();
                    },
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final restaurant = _restaurants[index];
                      return RestaurantCard(
                        restaurant: restaurant,
                        onTap: () => widget.onSelectRestaurant(restaurant),
                      );
                    },
                    childCount: _restaurants.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 32),
            ),
          ],
        ),
      ),
    );
  }
}
