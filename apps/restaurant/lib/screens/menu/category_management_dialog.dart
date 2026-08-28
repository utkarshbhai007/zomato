import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class CategoryManagementDialog extends StatefulWidget {
  final String restaurantId;
  final RestaurantRepository restaurantRepo;
  final VoidCallback onCategoriesChanged;

  const CategoryManagementDialog({
    super.key,
    required this.restaurantId,
    required this.restaurantRepo,
    required this.onCategoriesChanged,
  });

  static void show(
    BuildContext context, {
    required String restaurantId,
    required RestaurantRepository restaurantRepo,
    required VoidCallback onCategoriesChanged,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CategoryManagementDialog(
        restaurantId: restaurantId,
        restaurantRepo: restaurantRepo,
        onCategoriesChanged: onCategoriesChanged,
      ),
    );
  }

  @override
  State<CategoryManagementDialog> createState() => _CategoryManagementDialogState();
}

class _CategoryManagementDialogState extends State<CategoryManagementDialog> {
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final res = await widget.restaurantRepo.getCategories(widget.restaurantId);
    if (res.isSuccess) {
      if (mounted) {
        setState(() {
          _categories = res.successOrNull!;
          _isLoading = false;
        });
      }
    }
  }

  void _showAddEditCategoryModal({CategoryModel? existing}) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descController = TextEditingController(text: existing?.description ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Menu Category' : 'Edit Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Category Name', hintText: 'e.g. Starters, Biryani Specials'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Short Description', hintText: 'e.g. Clay oven roasted delicacies'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;

              if (existing == null) {
                final newCat = CategoryModel(
                  id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                  restaurantId: widget.restaurantId,
                  name: name,
                  description: descController.text.trim(),
                  sortOrder: _categories.length + 1,
                );
                await widget.restaurantRepo.addCategory(newCat);
              } else {
                final updated = CategoryModel(
                  id: existing.id,
                  restaurantId: existing.restaurantId,
                  name: name,
                  description: descController.text.trim(),
                  sortOrder: existing.sortOrder,
                );
                await widget.restaurantRepo.updateCategory(updated);
              }

              Navigator.pop(ctx);
              _loadCategories();
              widget.onCategoriesChanged();
            },
            child: Text(existing == null ? 'CREATE' : 'SAVE', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _deleteCategory(CategoryModel cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${cat.name}"?'),
        content: const Text('Are you sure you want to delete this category? Dishes inside will need to be reassigned.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () async {
              Navigator.pop(ctx);
              await widget.restaurantRepo.deleteCategory(cat.id);
              _loadCategories();
              widget.onCategoriesChanged();
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Menu Categories Management', style: AppTypography.titleMedium),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_categories.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(16), child: Text('No categories created yet.')))
          else
            ..._categories.map((cat) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.drag_indicator, color: Colors.grey),
                    title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: cat.description.isNotEmpty ? Text(cat.description, style: const TextStyle(fontSize: 11)) : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18, color: AppColors.primary),
                          onPressed: () => _showAddEditCategoryModal(existing: cat),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.nonVegRed),
                          onPressed: () => _deleteCategory(cat),
                        ),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 16),
          AppButton(
            text: '+ ADD NEW CATEGORY',
            onPressed: () => _showAddEditCategoryModal(),
          ),
        ],
      ),
    );
  }
}
