import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import '../../models/web_cart_model.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  final WebCartModel cart;
  final Function(MenuItemModel item) onAddItem;
  final Function(String itemId) onRemoveItem;
  final VoidCallback onOpenCart;
  final VoidCallback onBack;
  final RestaurantRepository? repository;

  const RestaurantDetailScreen({
    super.key,
    required this.restaurant,
    required this.cart,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.onOpenCart,
    required this.onBack,
    this.repository,
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  late final RestaurantRepository _repo;
  List<MenuItemModel> _menuItems = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  bool _isVegOnly = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? MockRestaurantRepository();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    final res = await _repo.getRestaurantMenuItems(widget.restaurant.id);
    if (res.isSuccess) {
      setState(() {
        _menuItems = res.successOrNull!;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...{..._menuItems.map((i) => i.categoryId)}];
    final filtered = _menuItems.where((i) {
      if (_isVegOnly && !i.isVeg) return false;
      if (_selectedCategory != 'All' && i.categoryId != _selectedCategory) return false;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Back Navigation Bar
        Row(
          children: [
            TextButton.icon(
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Back to Restaurants', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              onPressed: widget.onBack,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Restaurant Hero Card
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.restaurant.name,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.vegGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '${widget.restaurant.rating}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.star, color: Colors.white, size: 14),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.restaurant.cuisines.join(' • '),
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              widget.restaurant.address,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.timer_outlined, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          const Text('30-35 mins delivery', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 20),
                          const Icon(Icons.currency_rupee, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          const Text('₹350 for two', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(4)),
                            child: const Text('FSSAI: 11223344556677', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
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
        const SizedBox(height: 20),

        // Menu Filters Row
        Row(
          children: [
            // Veg Only Toggle
            FilterChip(
              avatar: const Icon(Icons.eco, color: AppColors.vegGreen, size: 16),
              label: const Text('Pure Veg Only', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              selected: _isVegOnly,
              selectedColor: AppColors.vegGreen.withOpacity(0.15),
              onSelected: (val) => setState(() => _isVegOnly = val),
            ),
            const SizedBox(width: 16),

            // Category Selector Chips
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((cat) {
                    final isSel = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: isSel,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                          color: isSel ? Colors.white : AppColors.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Menu Items List
        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (filtered.isEmpty)
          const EmptyStateWidget(
            title: 'No Menu Items Found',
            description: 'No dishes match the selected category or veg filter.',
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            itemBuilder: (context, idx) {
              final item = filtered[idx];
              final cartItem = widget.cart.items.where((i) => i.item.id == item.id).firstOrNull;
              final qty = cartItem?.quantity ?? 0;

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Item Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusChip.vegBadge(item.isVeg),
                                const SizedBox(width: 8),
                                if (item.isBestseller)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(4)),
                                    child: const Text('⭐ BESTSELLER', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.brown)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.formatMinor(item.priceMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                            const SizedBox(height: 6),
                            Text(item.description, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Add / Quantity Controller
                      Column(
                        children: [
                          if (qty == 0)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.vegGreen,
                                side: const BorderSide(color: AppColors.vegGreen, width: 1.5),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => widget.onAddItem(item),
                              child: const Text('ADD +', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            )
                          else
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 14, color: Colors.white),
                                    onPressed: () => widget.onRemoveItem(item.id),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 14, color: Colors.white),
                                    onPressed: () => widget.onAddItem(item),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
