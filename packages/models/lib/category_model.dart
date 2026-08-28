class CategoryModel {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final int sortOrder;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.description = '',
    this.sortOrder = 0,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'name': name,
      'description': description,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String? ?? 'rest_1',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      sortOrder: json['sortOrder'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
