import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  final Function(CartItemModel) onAddToCart;
  final VoidCallback onViewCart;
  final int cartItemCount;

  const RestaurantDetailScreen({
    super.key,
    required this.restaurant,
    required this.onAddToCart,
    required this.onViewCart,
    required this.cartItemCount,
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  final List<MenuItemModel> _menuItems = [
    const MenuItemModel(
      id: 'menu_1',
      restaurantId: 'rest_1',
      categoryId: 'cat_biryani',
      name: 'Special Dum Biryani',
      description: 'Slow-cooked aromatic basmati rice with choice spices and tender chicken piece',
      priceMinor: 32000, // ₹320.00
      isVeg: false,
      isBestseller: true,
    ),
    const MenuItemModel(
      id: 'menu_2',
      restaurantId: 'rest_1',
      categoryId: 'cat_biryani',
      name: 'Paneer Tikka Biryani',
      description: 'Fragrant biryani rice cooked with marinated cottage cheese cubes and herbs',
      priceMinor: 28000, // ₹280.00
      isVeg: true,
      isBestseller: false,
    ),
    const MenuItemModel(
      id: 'menu_3',
      restaurantId: 'rest_1',
      categoryId: 'cat_breads',
      name: 'Garlic Butter Naan',
      description: 'Freshly baked tandoori naan topped with garlic and butter',
      priceMinor: 6000, // ₹60.00
      isVeg: true,
      isBestseller: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.restaurant.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                ),
              ),
              background: Container(
                color: AppColors.primaryDark,
                child: widget.restaurant.bannerUrl != null
                    ? Image.network(widget.restaurant.bannerUrl!, fit: BoxFit.cover)
                    : const Icon(Icons.restaurant, size: 64, color: Colors.white30),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.restaurant.cuisines.join(', '), style: AppTypography.bodyMedium),
                            const SizedBox(height: 4),
                            Text(widget.restaurant.address, style: AppTypography.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.successGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 16, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              widget.restaurant.rating.toStringAsFixed(1),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  const Text('RECOMMENDED DISHES', style: AppTypography.titleLarge),
                  const SizedBox(height: 12),
                  ..._menuItems.map((item) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              StatusChip.vegBadge(item.isVeg),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (item.isBestseller)
                                      Text('★ BESTSELLER', style: AppTypography.bodySmall.copyWith(color: AppColors.warningOrange, fontWeight: FontWeight.bold)),
                                    Text(item.name, style: AppTypography.titleMedium),
                                    const SizedBox(height: 4),
                                    Text(
                                      CurrencyFormatter.formatMinor(item.priceMinor),
                                      style: AppTypography.titleMedium.copyWith(color: AppColors.primary),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(item.description, style: AppTypography.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 80,
                                child: AppButton(
                                  text: 'ADD',
                                  variant: AppButtonVariant.outline,
                                  onPressed: () {
                                    widget.onAddToCart(CartItemModel(item: item, quantity: 1));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Added ${item.name} to cart')),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.cartItemCount > 0
          ? Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.surfaceLight,
              child: AppButton(
                text: 'VIEW CART (${widget.cartItemCount} ITEMS)',
                onPressed: widget.onViewCart,
              ),
            )
          : null,
    );
  }
}
