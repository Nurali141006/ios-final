import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

/// Избранные товары. Храним сами товары (а не только id),
/// поэтому экран «Избранное» работает даже без интернета.
class FavoritesProvider extends ChangeNotifier {
  final StorageService? _storage;
  final Map<int, Product> _items = {};

  FavoritesProvider({this._storage, List<Product> initialItems = const []}) {
    for (final product in initialItems) {
      _items[product.id] = product;
    }
  }

  List<Product> get items => List.unmodifiable(_items.values);

  int get count => _items.length;

  bool isFavorite(int productId) => _items.containsKey(productId);

  Product? findById(int productId) => _items[productId];

  /// Добавляет в избранное или убирает, если товар уже там.
  void toggle(Product product) {
    if (_items.remove(product.id) == null) {
      _items[product.id] = product;
    }
    notifyListeners();
    _storage?.saveFavorites(items);
  }
}
