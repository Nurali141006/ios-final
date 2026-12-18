import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class StorageService {
  static const String _cartKey = 'cart_items';
  static const String _favoritesKey = 'favorite_products';
  static const String _themeKey = 'theme_mode';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  List<CartItem> loadCart() => _loadList(_cartKey, CartItem.fromJson);

  Future<void> saveCart(List<CartItem> items) =>
      _saveList(_cartKey, items.map((item) => item.toJson()));

  List<Product> loadFavorites() => _loadList(_favoritesKey, Product.fromJson);

  Future<void> saveFavorites(List<Product> products) =>
      _saveList(_favoritesKey, products.map((product) => product.toJson()));

  ThemeMode loadThemeMode() {
    final name = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  List<T> _loadList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Не удалось прочитать "$key": $e');
      _prefs.remove(key);
      return [];
    }
  }

  Future<void> _saveList(String key, Iterable<Map<String, dynamic>> items) =>
      _prefs.setString(key, jsonEncode(items.toList()));
}
