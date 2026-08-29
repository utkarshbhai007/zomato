// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async';
import 'dart:convert';
import 'package:models/models.dart';

const String _storageKey = 'pribite_live_orders_v2_key';

void saveOrdersToWebStorage(List<OrderModel> orders) {
  try {
    final jsonList = orders.map((o) => o.toJson()).toList();
    html.window.localStorage[_storageKey] = jsonEncode(jsonList);
  } catch (_) {}
}

List<OrderModel>? loadOrdersFromWebStorage() {
  try {
    final raw = html.window.localStorage[_storageKey];
    if (raw == null || raw.isEmpty) return null;
    final List<dynamic> jsonList = jsonDecode(raw);
    return jsonList.map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item))).toList();
  } catch (_) {
    return null;
  }
}

void listenToWebStorageEvents(Function(List<OrderModel>) onUpdated) {
  try {
    html.window.onStorage.listen((event) {
      if (event.key == _storageKey && event.newValue != null) {
        try {
          final List<dynamic> jsonList = jsonDecode(event.newValue!);
          final orders = jsonList.map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item))).toList();
          onUpdated(orders);
        } catch (_) {}
      }
    });

    Timer.periodic(const Duration(seconds: 1), (_) {
      final orders = loadOrdersFromWebStorage();
      if (orders != null && orders.isNotEmpty) {
        onUpdated(orders);
      }
    });
  } catch (_) {}
}
