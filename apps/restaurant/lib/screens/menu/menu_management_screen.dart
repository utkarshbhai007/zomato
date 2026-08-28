import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'category_management_dialog.dart';
import 'edit_menu_item_dialog.dart';

class MenuManagementScreen extends StatefulWidget {
  final String restaurantId;
  final RestaurantRepository restaurantRepo;

  const MenuManagementScreen({
    super.key,
    this.restaurantId = 'rest_1',
    required this.restaurantRepo,
  });

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  List<MenuItemModel> _menuItems = [];
  List<CategoryModel> _categories = [];
  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  String _sortBy = 'bestsellers'; // 'bestsellers', 'price_asc', 'price_desc', 'name'
  bool _isLoading = true;

  StreamSubscription<List<MenuItemModel>>? _streamSub;

  @override
  void initState() {
    super.initState();
    _loadData();
    _streamSub = widget.restaurantRepo.streamRestaurantMenuItems(widget.restaurantId).listen((items) {
      if (mounted) {
        setState(() => _menuItems = items);
      }
    });
  }

  @override
  void dispose() {
    _streamSub?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    final catRes = await widget.restaurantRepo.getCategories(widget.restaurantId);
    if (catRes.isSuccess) {
      _categories = catRes.successOrNull!;
    }

    final itemsRes = await widget.restaurantRepo.getRestaurantMenuItems(widget.restaurantId);
    if (itemsRes.isSuccess) {
      _menuItems = itemsRes.successOrNull!;
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _openCategoryManager() {
    CategoryManagementDialog.show(
      context,
      restaurantId: widget.restaurantId,
      restaurantRepo: widget.restaurantRepo,
      onCategoriesChanged: _loadData,
    );
  }

  void _openItemEditor({MenuItemModel? item}) {
    EditMenuItemDialog.show(
      context,
      existingItem: item,
      restaurantId: widget.restaurantId,
      categories: _categories,
      restaurantRepo: widget.restaurantRepo,
      onSaved: _loadData,
    );
  }

  void _deleteItem(MenuItemModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${item.name}"?'),
        content: const Text('Are you sure you want to delete this dish from the menu?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () async {
              Navigator.pop(ctx);
              await widget.restaurantRepo.deleteMenuItem(item.id);
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.name} removed from menu')),
              );
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _bulkUpdateAvailability(bool isAvailable) async {
    final categoryFilter = _selectedCategoryId == 'all' ? null : _selectedCategoryId;
    await widget.restaurantRepo.bulkUpdateAvailability(
      widget.restaurantId,
      categoryId: categoryFilter,
      isAvailable: isAvailable,
    );
    _loadData();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated stock availability for selected items')),
    );
  }

  List<MenuItemModel> _getFilteredAndSortedItems() {
    List<MenuItemModel> list = List.from(_menuItems);

    if (_selectedCategoryId != 'all') {
      list = list.where((i) => i.categoryId == _selectedCategoryId).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((i) => i.name.toLowerCase().contains(q) || i.description.toLowerCase().contains(q)).toList();
    }

    switch (_sortBy) {
      case 'bestsellers':
        list.sort((a, b) => (b.isBestseller ? 1 : 0).compareTo(a.isBestseller ? 1 : 0));
        break;
      case 'price_asc':
        list.sort((a, b) => a.priceMinor.compareTo(b.priceMinor));
        break;
      case 'price_desc':
        list.sort((a, b) => b.priceMinor.compareTo(a.priceMinor));
        break;
      case 'name':
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final displayedItems = _getFilteredAndSortedItems();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Top Search & Sort Row
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _searchQuery = v.trim()),
                          decoration: InputDecoration(
                            hintText: 'Search menu dishes...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            filled: true,
                            fillColor: const Color(0xFFF8F9FA),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _sortBy,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.sort, color: AppColors.primary),
                        items: const [
                          DropdownMenuItem(value: 'bestsellers', child: Text('Bestsellers ⭐', style: TextStyle(fontSize: 11))),
                          DropdownMenuItem(value: 'price_asc', child: Text('Price: Low to High', style: TextStyle(fontSize: 11))),
                          DropdownMenuItem(value: 'price_desc', child: Text('Price: High to Low', style: TextStyle(fontSize: 11))),
                          DropdownMenuItem(value: 'name', child: Text('Name (A-Z)', style: TextStyle(fontSize: 11))),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _sortBy = v);
                        },
                      ),
                    ],
                  ),
                ),

                // Category Chips Strip + Manage Categories
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text('All (${_menuItems.length})', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _selectedCategoryId == 'all' ? Colors.white : AppColors.textPrimary)),
                          selected: _selectedCategoryId == 'all',
                          selectedColor: AppColors.primary,
                          onSelected: (sel) {
                            if (sel) setState(() => _selectedCategoryId = 'all');
                          },
                        ),
                        const SizedBox(width: 6),
                        ..._categories.map((cat) {
                          final count = _menuItems.where((i) => i.categoryId == cat.id).length;
                          final isSel = _selectedCategoryId == cat.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text('${cat.name} ($count)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.textPrimary)),
                              selected: isSel,
                              selectedColor: AppColors.primary,
                              onSelected: (sel) {
                                if (sel) setState(() => _selectedCategoryId = cat.id);
                              },
                            ),
                          );
                        }),
                        ActionChip(
                          avatar: const Icon(Icons.settings, size: 14, color: AppColors.primary),
                          label: const Text('CATEGORIES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          onPressed: _openCategoryManager,
                        ),
                      ],
                    ),
                  ),
                ),

                // Bulk Stock Actions Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('BULK STOCK CONTROLS:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _bulkUpdateAvailability(true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                              child: const Text('ALL IN-STOCK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => _bulkUpdateAvailability(false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: AppColors.nonVegRed.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                              child: const Text('ALL OUT-OF-STOCK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.nonVegRed)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Dishes List
                Expanded(
                  child: displayedItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.restaurant_menu, size: 48, color: Colors.grey),
                              const SizedBox(height: 12),
                              const Text('No menu items found.', style: TextStyle(color: Colors.grey)),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                onPressed: () => _openItemEditor(),
                                child: const Text('ADD NEW DISH', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: displayedItems.length,
                          itemBuilder: (ctx, i) {
                            final item = displayedItems[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Visual Avatar & Veg/Non-Veg marker
                                    Column(
                                      children: [
                                        Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryLight.withOpacity(0.5),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Center(
                                            child: Text(
                                              (item.imageUrl != null && item.imageUrl!.isNotEmpty) ? item.imageUrl! : (item.isVeg ? '🥗' : '🍗'),
                                              style: const TextStyle(fontSize: 24),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: item.isVeg ? AppColors.vegGreen : AppColors.nonVegRed, width: 1.5),
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                          child: Icon(Icons.circle, size: 8, color: item.isVeg ? AppColors.vegGreen : AppColors.nonVegRed),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 12),

                                    // Dish Details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.name,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    decoration: item.isAvailable ? null : TextDecoration.lineThrough,
                                                  ),
                                                ),
                                              ),
                                              if (item.isBestseller)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(4)),
                                                  child: const Text('⭐ BESTSELLER', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange)),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            CurrencyFormatter.formatMinor(item.priceMinor),
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                                          ),
                                          if (item.description.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              item.description,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                            ),
                                          ],
                                          if (item.addOnGroups.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              'Add-ons: ${item.addOnGroups.first.options.map((o) => o.name).join(", ")}',
                                              style: const TextStyle(fontSize: 10, color: Colors.teal, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                          const SizedBox(height: 8),

                                          // Stock switch & Actions
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    item.isAvailable ? 'IN STOCK' : 'SOLD OUT',
                                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: item.isAvailable ? AppColors.vegGreen : AppColors.nonVegRed),
                                                  ),
                                                  Transform.scale(
                                                    scale: 0.8,
                                                    child: Switch(
                                                      value: item.isAvailable,
                                                      activeColor: AppColors.vegGreen,
                                                      onChanged: (val) async {
                                                        final updated = MenuItemModel(
                                                          id: item.id,
                                                          restaurantId: item.restaurantId,
                                                          categoryId: item.categoryId,
                                                          name: item.name,
                                                          description: item.description,
                                                          priceMinor: item.priceMinor,
                                                          isVeg: item.isVeg,
                                                          isAvailable: val,
                                                          isBestseller: item.isBestseller,
                                                          imageUrl: item.imageUrl,
                                                          addOnGroups: item.addOnGroups,
                                                        );
                                                        await widget.restaurantRepo.updateMenuItem(updated);
                                                        _loadData();
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.edit, size: 18, color: AppColors.primary),
                                                    onPressed: () => _openItemEditor(item: item),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.nonVegRed),
                                                    onPressed: () => _deleteItem(item),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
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
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('ADD DISH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _openItemEditor(),
      ),
    );
  }
}
