import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class SearchScreen extends StatefulWidget {
  final RestaurantRepository restaurantRepo;
  final Function(RestaurantModel) onSelectRestaurant;
  final Function(CartItemModel) onAddToCart;
  final VoidCallback onBack;

  const SearchScreen({
    super.key,
    required this.restaurantRepo,
    required this.onSelectRestaurant,
    required this.onAddToCart,
    required this.onBack,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<RestaurantModel> _restaurants = [];
  List<MenuItemModel> _dishes = [];
  bool _isLoading = false;

  // Search History
  final List<String> _recentSearches = [
    'Biryani',
    'Paneer Butter Masala',
    'Butter Naan',
    'Pizza',
    'Dosa',
  ];

  final List<String> _trendingKeywords = [
    'Chicken Dum Biryani',
    'Tandoori Roti',
    'Veg Hakka Noodles',
    'Margherita Pizza',
    'Cold Coffee',
    'Gulab Jamun',
  ];

  // Filter States
  String _selectedCuisine = 'All';
  String _dietaryFilter = 'all'; // all, veg, nonveg
  double _minRating = 0.0;
  bool _filterFreeDelivery = false;
  bool _filterOffersOnly = false;
  bool _filterOpenNow = false;
  double _maxDistanceKm = 10.0;
  String _sortBy = 'relevance'; // relevance, rating, time, distance, cost

  final List<String> _cuisines = [
    'All',
    'Biryani',
    'North Indian',
    'South Indian',
    'Pizza',
    'Burgers',
    'Chinese',
    'Mughlai',
    'Desserts',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _performSearch('');
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    setState(() => _isLoading = true);

    if (query.trim().isNotEmpty && !_recentSearches.contains(query.trim())) {
      _recentSearches.insert(0, query.trim());
      if (_recentSearches.length > 8) _recentSearches.removeLast();
    }

    final restRes = await widget.restaurantRepo.getNearbyRestaurants(
      lat: 12.9716,
      lng: 77.5946,
      searchQuery: query.isEmpty ? null : query,
      cuisineFilter: _selectedCuisine == 'All' ? null : _selectedCuisine,
      isVegOnly: _dietaryFilter == 'veg' ? true : null,
    );

    final dishRes = await widget.restaurantRepo.searchDishes(query);

    if (mounted) {
      List<RestaurantModel> restList = restRes.isSuccess ? restRes.successOrNull! : [];
      List<MenuItemModel> dishList = dishRes.isSuccess ? dishRes.successOrNull! : [];

      // Apply in-memory advanced filters
      if (_minRating > 0) {
        restList = restList.where((r) => r.rating >= _minRating).toList();
      }
      if (_filterOpenNow) {
        restList = restList.where((r) => r.isOpen).toList();
      }
      if (_dietaryFilter == 'veg') {
        dishList = dishList.where((d) => d.isVeg).toList();
      } else if (_dietaryFilter == 'nonveg') {
        dishList = dishList.where((d) => !d.isVeg).toList();
      }

      // Apply Sorting
      if (_sortBy == 'rating') {
        restList.sort((a, b) => b.rating.compareTo(a.rating));
      } else if (_sortBy == 'cost') {
        dishList.sort((a, b) => a.priceMinor.compareTo(b.priceMinor));
      }

      setState(() {
        _restaurants = restList;
        _dishes = dishList;
        _isLoading = false;
      });
    }
  }

  void _openFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filters & Sorting', style: AppTypography.titleMedium),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _selectedCuisine = 'All';
                        _dietaryFilter = 'all';
                        _minRating = 0.0;
                        _filterFreeDelivery = false;
                        _filterOffersOnly = false;
                        _filterOpenNow = false;
                        _sortBy = 'relevance';
                      });
                    },
                    child: const Text('Reset All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              // Sort By
              const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Relevance'),
                    selected: _sortBy == 'relevance',
                    onSelected: (val) => setModalState(() => _sortBy = 'relevance'),
                  ),
                  ChoiceChip(
                    label: const Text('Rating (High to Low) ⭐'),
                    selected: _sortBy == 'rating',
                    onSelected: (val) => setModalState(() => _sortBy = 'rating'),
                  ),
                  ChoiceChip(
                    label: const Text('Fastest Delivery ⚡'),
                    selected: _sortBy == 'time',
                    onSelected: (val) => setModalState(() => _sortBy = 'time'),
                  ),
                  ChoiceChip(
                    label: const Text('Price (Low to High) ₹'),
                    selected: _sortBy == 'cost',
                    onSelected: (val) => setModalState(() => _sortBy = 'cost'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Dietary Preference
              const Text('Dietary Preference', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('All Foods'),
                    selected: _dietaryFilter == 'all',
                    onSelected: (val) => setModalState(() => _dietaryFilter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Pure Veg 🌱'),
                    selected: _dietaryFilter == 'veg',
                    onSelected: (val) => setModalState(() => _dietaryFilter = 'veg'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Non-Veg 🍗'),
                    selected: _dietaryFilter == 'nonveg',
                    onSelected: (val) => setModalState(() => _dietaryFilter = 'nonveg'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Rating Filter
              const Text('Rating', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Any Rating'),
                    selected: _minRating == 0.0,
                    onSelected: (val) => setModalState(() => _minRating = 0.0),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('4.0+ ⭐'),
                    selected: _minRating == 4.0,
                    onSelected: (val) => setModalState(() => _minRating = 4.0),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('4.5+ ⭐'),
                    selected: _minRating == 4.5,
                    onSelected: (val) => setModalState(() => _minRating = 4.5),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Toggles
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Open Restaurants Only', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                value: _filterOpenNow,
                activeColor: AppColors.primary,
                onChanged: (val) => setModalState(() => _filterOpenNow = val),
              ),

              const SizedBox(height: 16),
              AppButton(
                text: 'APPLY FILTERS',
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() {});
                  _performSearch(_searchController.text);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: widget.onBack,
        ),
        titleSpacing: 0,
        title: Container(
          height: 42,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: false,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search restaurants, cuisines, dishes...',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.primary),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _performSearch('');
                      },
                    )
                  : IconButton(
                      icon: const Icon(Icons.mic, size: 20, color: AppColors.primary),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Listening... Say "Biryani" or "Pizza"')),
                        );
                      },
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'Restaurants (${_restaurants.length})'),
            Tab(text: 'Dishes (${_dishes.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filter Chips Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.tune, size: 16, color: AppColors.primary),
                    label: const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    onPressed: _openFilterBottomSheet,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Pure Veg 🌱', style: TextStyle(fontSize: 12)),
                    selected: _dietaryFilter == 'veg',
                    selectedColor: AppColors.primaryLight,
                    onSelected: (val) {
                      setState(() => _dietaryFilter = val ? 'veg' : 'all');
                      _performSearch(_searchController.text);
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Rating 4.0+ ⭐', style: TextStyle(fontSize: 12)),
                    selected: _minRating == 4.0,
                    selectedColor: AppColors.primaryLight,
                    onSelected: (val) {
                      setState(() => _minRating = val ? 4.0 : 0.0);
                      _performSearch(_searchController.text);
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Open Now', style: TextStyle(fontSize: 12)),
                    selected: _filterOpenNow,
                    selectedColor: AppColors.primaryLight,
                    onSelected: (val) {
                      setState(() => _filterOpenNow = val);
                      _performSearch(_searchController.text);
                    },
                  ),
                  const SizedBox(width: 8),
                  ..._cuisines.where((c) => c != 'All').map((c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(c, style: const TextStyle(fontSize: 12)),
                          selected: _selectedCuisine == c,
                          selectedColor: AppColors.primaryLight,
                          onSelected: (val) {
                            setState(() => _selectedCuisine = val ? c : 'All');
                            _performSearch(_searchController.text);
                          },
                        ),
                      )),
                ],
              ),
            ),
          ),

          // Search Suggestions / Recent Searches if query is empty
          if (_searchController.text.isEmpty) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('RECENT SEARCHES', style: AppTypography.bodySmall),
                      GestureDetector(
                        onTap: () => setState(() => _recentSearches.clear()),
                        child: const Text('Clear All', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _recentSearches
                        .map((query) => GestureDetector(
                              onTap: () {
                                _searchController.text = query;
                                _performSearch(query);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.history, size: 14, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(query, style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text('POPULAR DISHES', style: AppTypography.bodySmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _trendingKeywords
                        .map((kw) => GestureDetector(
                              onTap: () {
                                _searchController.text = kw;
                                _performSearch(kw);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(kw, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],

          // Tab Views
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      // Tab 0: Restaurants Results
                      _restaurants.isEmpty
                          ? EmptyStateWidget(
                              title: 'No Restaurants Found',
                              description: 'We couldn\'t find any restaurants matching "${_searchController.text}".',
                              icon: Icons.restaurant,
                              actionButton: AppButton(
                                text: 'CLEAR SEARCH',
                                width: 160,
                                onPressed: () {
                                  _searchController.clear();
                                  _performSearch('');
                                },
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _restaurants.length,
                              itemBuilder: (context, index) {
                                final r = _restaurants[index];
                                return RestaurantCard(
                                  restaurant: r,
                                  onTap: () => widget.onSelectRestaurant(r),
                                );
                              },
                            ),

                      // Tab 1: Dishes Results
                      _dishes.isEmpty
                          ? EmptyStateWidget(
                              title: 'No Dishes Found',
                              description: 'No menu items matching "${_searchController.text}".',
                              icon: Icons.fastfood,
                              actionButton: AppButton(
                                text: 'SEARCH POPULAR',
                                width: 160,
                                onPressed: () {
                                  _searchController.text = 'Biryani';
                                  _performSearch('Biryani');
                                },
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _dishes.length,
                              itemBuilder: (context, index) {
                                final dish = _dishes[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        // Veg / Non-Veg Icon
                                        Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: dish.isVeg ? AppColors.vegGreen : AppColors.nonVegRed, width: 1.5),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Icon(
                                            Icons.circle,
                                            size: 10,
                                            color: dish.isVeg ? AppColors.vegGreen : AppColors.nonVegRed,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                dish.name,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                CurrencyFormatter.formatMinor(dish.priceMinor),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                dish.description,
                                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: AppColors.primary,
                                            side: const BorderSide(color: AppColors.primary),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                          ),
                                          onPressed: () {
                                            widget.onAddToCart(CartItemModel(item: dish, quantity: 1));
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Added "${dish.name}" to cart!')),
                                            );
                                          },
                                          child: const Text('ADD +', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
