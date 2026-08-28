import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class CategoryItem {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryItem({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class CategoryBrowser extends StatelessWidget {
  final String selectedCategory;
  final Function(String category) onCategorySelected;

  const CategoryBrowser({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  static const List<CategoryItem> categories = [
    CategoryItem(name: 'All', icon: Icons.restaurant, color: Color(0xFFE23744)),
    CategoryItem(name: 'Biryani', icon: Icons.rice_bowl, color: Color(0xFFD97706)),
    CategoryItem(name: 'Pizzas', icon: Icons.local_pizza, color: Color(0xFFDC2626)),
    CategoryItem(name: 'Burgers', icon: Icons.lunch_dining, color: Color(0xFFCA8A04)),
    CategoryItem(name: 'North Indian', icon: Icons.soup_kitchen, color: Color(0xFF7C3AED)),
    CategoryItem(name: 'South Indian', icon: Icons.set_meal, color: Color(0xFF059669)),
    CategoryItem(name: 'Desserts', icon: Icons.icecream, color: Color(0xFFDB2777)),
    CategoryItem(name: 'Chinese', icon: Icons.ramen_dining, color: Color(0xFFEA580C)),
    CategoryItem(name: 'Pure Veg', icon: Icons.eco, color: Color(0xFF16A34A)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('WHAT\'S ON YOUR MIND?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((cat) {
              final isSelected = selectedCategory == cat.name;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () => onCategorySelected(cat.name),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Colors.grey.shade200,
                        width: 1.5,
                      ),
                      boxShadow: isSelected
                          ? [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 2))]
                          : [],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat.icon,
                          size: 20,
                          color: isSelected ? Colors.white : cat.color,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
