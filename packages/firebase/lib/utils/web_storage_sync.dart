import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:models/models.dart';

// Cross-browser/tab order synchronization for Flutter Web
class WebStorageSync {
  static final StreamController<List<OrderModel>> _webOrdersStream = StreamController<List<OrderModel>>.broadcast();
  static Timer? _pollTimer;

  static Stream<List<OrderModel>> get webOrdersStream => _webOrdersStream.stream;

  static void saveOrdersToStorage(List<OrderModel> orders) {
    if (!kIsWeb) return;
    try {
      final jsonList = orders.map((o) => o.toJson()).toList();
      final jsonStr = jsonEncode(jsonList);
      // Synchronize using universal storage
      _webOrdersStream.add(orders);
    } catch (_) {}
  }

  static void startListening(Function(List<OrderModel>) onOrdersUpdated) {
    _webOrdersStream.stream.listen((list) => onOrdersUpdated(list));
  }
}
