import 'add_on_model.dart';
import 'menu_item_model.dart';

class CartItemModel {
  final MenuItemModel item;
  final int quantity;
  final List<AddOnOption> selectedAddOns;

  const CartItemModel({
    required this.item,
    required this.quantity,
    this.selectedAddOns = const [],
  });

  int get unitPriceMinor {
    int addOnsTotal = 0;
    for (final addOn in selectedAddOns) {
      addOnsTotal += addOn.priceMinor;
    }
    return item.priceMinor + addOnsTotal;
  }

  int get itemTotalMinor => unitPriceMinor * quantity;

  Map<String, dynamic> toJson() {
    return {
      'item': item.toJson(),
      'quantity': quantity,
      'selectedAddOns': selectedAddOns.map((e) => e.toJson()).toList(),
    };
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      item: MenuItemModel.fromJson(json['item'] as Map<String, dynamic>),
      quantity: json['quantity'] as int? ?? 1,
      selectedAddOns: (json['selectedAddOns'] as List<dynamic>?)
              ?.map((e) => AddOnOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class CartModel {
  final String userId;
  final String? restaurantId;
  final List<CartItemModel> items;
  final String? couponCode;
  final DateTime updatedAt;

  const CartModel({
    required this.userId,
    this.restaurantId,
    this.items = const [],
    this.couponCode,
    required this.updatedAt,
  });

  int get itemsSubtotalMinor {
    int sum = 0;
    for (final item in items) {
      sum += item.itemTotalMinor;
    }
    return sum;
  }

  bool get isEmpty => items.isEmpty;

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'restaurantId': restaurantId,
      'items': items.map((e) => e.toJson()).toList(),
      'couponCode': couponCode,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      userId: json['userId'] as String,
      restaurantId: json['restaurantId'] as String?,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      couponCode: json['couponCode'] as String?,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}
