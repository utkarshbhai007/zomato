import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class EditMenuItemDialog extends StatefulWidget {
  final MenuItemModel? existingItem;
  final String restaurantId;
  final List<CategoryModel> categories;
  final RestaurantRepository restaurantRepo;
  final VoidCallback onSaved;

  const EditMenuItemDialog({
    super.key,
    this.existingItem,
    required this.restaurantId,
    required this.categories,
    required this.restaurantRepo,
    required this.onSaved,
  });

  static void show(
    BuildContext context, {
    MenuItemModel? existingItem,
    required String restaurantId,
    required List<CategoryModel> categories,
    required RestaurantRepository restaurantRepo,
    required VoidCallback onSaved,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditMenuItemDialog(
        existingItem: existingItem,
        restaurantId: restaurantId,
        categories: categories,
        restaurantRepo: restaurantRepo,
        onSaved: onSaved,
      ),
    );
  }

  @override
  State<EditMenuItemDialog> createState() => _EditMenuItemDialogState();
}

class _EditMenuItemDialogState extends State<EditMenuItemDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;

  late String _categoryId;
  late bool _isVeg;
  late bool _isBestseller;
  late bool _isAvailable;
  late String _selectedEmoji;
  List<AddOnOption> _customAddOns = [];

  final List<String> _emojiOptions = ['🍲', '🍕', '🥗', '🍗', '🍛', '🍰', '🥤', '🍔', '🌮', '🥟'];

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _descController = TextEditingController(text: item?.description ?? '');
    _priceController = TextEditingController(text: item != null ? (item.priceMinor / 100).toStringAsFixed(0) : '');

    _categoryId = item?.categoryId ?? (widget.categories.isNotEmpty ? widget.categories.first.id : 'cat_biryani');
    _isVeg = item?.isVeg ?? true;
    _isBestseller = item?.isBestseller ?? false;
    _isAvailable = item?.isAvailable ?? true;
    _selectedEmoji = (item?.imageUrl != null && item!.imageUrl!.isNotEmpty) ? item.imageUrl! : '🍲';

    if (item != null && item.addOnGroups.isNotEmpty) {
      _customAddOns = List.from(item.addOnGroups.first.options);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showAddOnOptionDialog() {
    final titleController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Customization / Add-on'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Add-on Name', hintText: 'e.g. Extra Gravy / Cheese'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Additional Price (₹)', prefixText: '₹ '),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              final name = titleController.text.trim();
              final priceStr = priceController.text.trim();
              if (name.isEmpty) return;

              final priceDouble = double.tryParse(priceStr) ?? 0.0;
              setState(() {
                _customAddOns.add(AddOnOption(
                  id: 'addon_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  priceMinor: (priceDouble * 100).toInt(),
                ));
              });
              Navigator.pop(ctx);
            },
            child: const Text('ADD', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _saveItem() async {
    final name = _nameController.text.trim();
    final priceStr = _priceController.text.trim();
    if (name.isEmpty || priceStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter dish name and price')),
      );
      return;
    }

    final priceDouble = double.tryParse(priceStr) ?? 100.0;
    final List<AddOnGroup> addOnGroups = _customAddOns.isNotEmpty
        ? [
            AddOnGroup(
              id: 'group_addons',
              title: 'Custom Add-ons',
              minSelection: 0,
              maxSelection: _customAddOns.length,
              options: _customAddOns,
            )
          ]
        : <AddOnGroup>[];

    if (widget.existingItem == null) {
      final newItem = MenuItemModel(
        id: 'item_${DateTime.now().millisecondsSinceEpoch}',
        restaurantId: widget.restaurantId,
        categoryId: _categoryId,
        name: name,
        description: _descController.text.trim(),
        priceMinor: (priceDouble * 100).toInt(),
        isVeg: _isVeg,
        isAvailable: _isAvailable,
        isBestseller: _isBestseller,
        imageUrl: _selectedEmoji,
        addOnGroups: addOnGroups,
      );
      await widget.restaurantRepo.addMenuItem(newItem);
    } else {
      final updated = MenuItemModel(
        id: widget.existingItem!.id,
        restaurantId: widget.existingItem!.restaurantId,
        categoryId: _categoryId,
        name: name,
        description: _descController.text.trim(),
        priceMinor: (priceDouble * 100).toInt(),
        isVeg: _isVeg,
        isAvailable: _isAvailable,
        isBestseller: _isBestseller,
        imageUrl: _selectedEmoji,
        addOnGroups: addOnGroups,
      );
      await widget.restaurantRepo.updateMenuItem(updated);
    }

    Navigator.pop(context);
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.existingItem == null ? 'Add New Menu Item' : 'Edit Menu Item', style: AppTypography.titleMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 12),

            // Emoji / Visual Theme Picker
            const Text('Dish Visual Avatar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _emojiOptions.map((e) {
                  final isSel = _selectedEmoji == e;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedEmoji = e),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.primaryLight : Colors.grey.shade100,
                        border: Border.all(color: isSel ? AppColors.primary : Colors.grey.shade300, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Dish Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Dish Name *', hintText: 'e.g. Dum Biryani / Butter Chicken'),
            ),
            const SizedBox(height: 12),

            // Category & Price
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: widget.categories.any((c) => c.id == _categoryId) ? _categoryId : widget.categories.firstOrNull?.id,
                    decoration: const InputDecoration(labelText: 'Category *'),
                    items: widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _categoryId = val);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (₹) *', prefixText: '₹ '),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Short Description', hintText: 'Ingredients, spice level, serving size...'),
            ),
            const SizedBox(height: 14),

            // Veg/Non-Veg Toggle & Bestseller
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _isVeg = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _isVeg ? AppColors.vegGreen.withOpacity(0.1) : Colors.white,
                        border: Border.all(color: _isVeg ? AppColors.vegGreen : Colors.grey.shade300, width: 1.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.circle, color: AppColors.vegGreen, size: 14),
                          const SizedBox(width: 6),
                          Text('Pure Veg', style: TextStyle(fontWeight: FontWeight.bold, color: _isVeg ? AppColors.vegGreen : AppColors.textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _isVeg = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: !_isVeg ? AppColors.nonVegRed.withOpacity(0.1) : Colors.white,
                        border: Border.all(color: !_isVeg ? AppColors.nonVegRed : Colors.grey.shade300, width: 1.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.circle, color: AppColors.nonVegRed, size: 14),
                          const SizedBox(width: 6),
                          Text('Non-Veg', style: TextStyle(fontWeight: FontWeight.bold, color: !_isVeg ? AppColors.nonVegRed : AppColors.textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as Bestseller / Chef Special ⭐', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              value: _isBestseller,
              activeColor: Colors.amber.shade800,
              onChanged: (val) => setState(() => _isBestseller = val),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('In-Stock & Available for Customers', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              value: _isAvailable,
              activeColor: AppColors.vegGreen,
              onChanged: (val) => setState(() => _isAvailable = val),
            ),
            const Divider(height: 16),

            // Custom Add-ons & Variants Manager
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Custom Add-ons & Variants', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('ADD OPTION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  onPressed: _showAddOnOptionDialog,
                ),
              ],
            ),
            if (_customAddOns.isEmpty)
              const Text('No add-on customizations added.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary))
            else
              ..._customAddOns.map((opt) => Chip(
                    label: Text('${opt.name} (+${CurrencyFormatter.formatMinor(opt.priceMinor)})', style: const TextStyle(fontSize: 11)),
                    deleteIcon: const Icon(Icons.close, size: 14),
                    onDeleted: () => setState(() => _customAddOns.remove(opt)),
                  )),

            const SizedBox(height: 20),
            AppButton(
              text: widget.existingItem == null ? 'CREATE MENU ITEM ➔' : 'SAVE CHANGES ➔',
              onPressed: _saveItem,
            ),
          ],
        ),
      ),
    ),
  );
}
}
