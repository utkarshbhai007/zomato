import 'package:models/models.dart';

class WebCartItem {
  final MenuItemModel item;
  int quantity;
  final String? notes;

  WebCartItem({
    required this.item,
    this.quantity = 1,
    this.notes,
  });

  int get totalMinor => item.priceMinor * quantity;
}

class WebCartModel {
  String? restaurantId;
  String? restaurantName;
  final List<WebCartItem> items;
  String? couponCode;
  int discountMinor;

  WebCartModel({
    this.restaurantId,
    this.restaurantName,
    List<WebCartItem>? items,
    this.couponCode,
    this.discountMinor = 0,
  }) : items = items ?? [];

  bool get isEmpty => items.isEmpty;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  int get subtotalMinor => items.fold(0, (sum, i) => sum + i.totalMinor);

  int get deliveryFeeMinor => subtotalMinor > 49900 || isEmpty ? 0 : 3500; // Free delivery over ₹499
  int get platformFeeMinor => isEmpty ? 0 : 500; // ₹5.00
  int get packagingFeeMinor => isEmpty ? 0 : 1500; // ₹15.00
  int get gstTaxMinor => (subtotalMinor * 0.05).round(); // 5% GST

  int get grandTotalMinor {
    if (isEmpty) return 0;
    final total = subtotalMinor + deliveryFeeMinor + platformFeeMinor + packagingFeeMinor + gstTaxMinor - discountMinor;
    return total > 0 ? total : 0;
  }

  void addItem(MenuItemModel item, String restId, String restName) {
    if (restaurantId != null && restaurantId != restId) {
      items.clear();
      couponCode = null;
      discountMinor = 0;
    }
    restaurantId = restId;
    restaurantName = restName;

    final existingIdx = items.indexWhere((i) => i.item.id == item.id);
    if (existingIdx != -1) {
      items[existingIdx].quantity++;
    } else {
      items.add(WebCartItem(item: item, quantity: 1));
    }
  }

  void removeItem(String itemId) {
    final existingIdx = items.indexWhere((i) => i.item.id == itemId);
    if (existingIdx != -1) {
      if (items[existingIdx].quantity > 1) {
        items[existingIdx].quantity--;
      } else {
        items.removeAt(existingIdx);
      }
    }
    if (items.isEmpty) {
      restaurantId = null;
      restaurantName = null;
      couponCode = null;
      discountMinor = 0;
    }
  }

  void applyCoupon(String code) {
    final c = code.trim().toUpperCase();
    if (c == 'WELCOME50' || c == 'FEAST50') {
      couponCode = c;
      // 50% discount up to ₹100
      final calculated = (subtotalMinor * 0.5).round();
      discountMinor = calculated > 10000 ? 10000 : calculated;
    } else if (c == 'FLAT100') {
      couponCode = c;
      discountMinor = 10000; // ₹100 flat
    }
  }

  void removeCoupon() {
    couponCode = null;
    discountMinor = 0;
  }

  void clear() {
    items.clear();
    restaurantId = null;
    restaurantName = null;
    couponCode = null;
    discountMinor = 0;
  }
}
