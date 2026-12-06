import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Локальное хранилище на диске (SharedPreferences).
/// Создаётся один раз в main() до runApp(), поэтому чтение синхронное:
/// данные уже загружены в память при старте приложения.
class StorageService {
  static const String _cartKey = 'cart_items';
  static const String _favoritesKey = 'favorite_products';
  static const String _themeKey = 'theme_mode';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  /// Открывает хранилище. Вызывается в main() один раз.
  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // ---------- Корзина ----------

  /// Читает сохранённую корзину. Если данных нет или они повреждены —
  /// возвращает пустой список, чтобы приложение не упало на старте.
  List<CartItem> loadCart() => _loadList(_cartKey, CartItem.fromJson);

  /// Сохраняет корзину как JSON-строку:
  /// `List<CartItem>` → `List<Map>` (toJson) → `String` (jsonEncode).
  Future<void> saveCart(List<CartItem> items) =>
      _saveList(_cartKey, items.map((item) => item.toJson()));

  // ---------- Избранное ----------

  List<Product> loadFavorites() => _loadList(_favoritesKey, Product.fromJson);

  Future<void> saveFavorites(List<Product> products) =>
      _saveList(_favoritesKey, products.map((product) => product.toJson()));

  // ---------- Тема ----------

  /// Читает тему. Храним имя значения enum: 'light', 'dark' или 'system'.
  /// Если ничего не сохранено (первый запуск) — тема как в системе.
  ThemeMode loadThemeMode() {
    final name = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  // ---------- Общие помощники ----------

  /// Читает JSON-список по ключу и превращает каждый элемент через [fromJson].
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
