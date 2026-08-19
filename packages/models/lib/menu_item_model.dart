import 'add_on_model.dart';

class MenuItemModel {
  final String id;
  final String restaurantId;
  final String categoryId;
  final String name;
  final String description;
  final int priceMinor; // In minor units (paise)
  final bool isVeg;
  final bool isAvailable;
  final bool isBestseller;
  final String? imageUrl;
  final List<AddOnGroup> addOnGroups;

  const MenuItemModel({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.priceMinor,
    required this.isVeg,
    this.isAvailable = true,
    this.isBestseller = false,
    this.imageUrl,
    this.addOnGroups = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'priceMinor': priceMinor,
      'isVeg': isVeg,
      'isAvailable': isAvailable,
      'isBestseller': isBestseller,
      'imageUrl': imageUrl,
      'addOnGroups': addOnGroups.map((e) => e.toJson()).toList(),
    };
  }

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String,
      categoryId: json['categoryId'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priceMinor: json['priceMinor'] as int? ?? 0,
      isVeg: json['isVeg'] as bool? ?? true,
      isAvailable: json['isAvailable'] as bool? ?? true,
      isBestseller: json['isBestseller'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      addOnGroups: (json['addOnGroups'] as List<dynamic>?)
              ?.map((e) => AddOnGroup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
