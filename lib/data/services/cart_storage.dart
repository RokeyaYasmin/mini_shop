import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';

class CartStorage {
  CartStorage(this._prefs);

  final SharedPreferences _prefs;

  static const String _key = 'cart_items';

  Future<void> save(List<CartItem> items) async {
    final String jsonString = jsonEncode(
      items.map((CartItem item) => item.toJson()).toList(),
    );
    await _prefs.setString(_key, jsonString);
  }

  List<CartItem> load() {
    final String? jsonString = _prefs.getString(_key);
    if (jsonString == null) return <CartItem>[];
    try {
      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded
          .map((dynamic e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <CartItem>[];
    }
  }
}
