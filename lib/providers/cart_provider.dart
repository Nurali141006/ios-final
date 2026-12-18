import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/cart_promotion.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  final StorageService? _storage;

  CartPromotion _promotion = CartPromotion.empty;

  CartProvider({this._storage, List<CartItem> initialItems = const []}) {
    for (final item in initialItems) {
      _items[item.product.id] = item;
    }
    _promotion = CartPromotion.calculate(_items.values);
  }

  void _onChanged() {
    _promotion = CartPromotion.calculate(_items.values);
    notifyListeners();
    _storage?.saveCart(items);
  }

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  int get totalCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  CartPromotion get promotion => _promotion;

  double get subtotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get discount => _promotion.discount;

  double get total => subtotal - discount;

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  void add(Product product) {
    final existing = _items[product.id];
    _items[product.id] = existing == null
        ? CartItem(product: product)
        : existing.copyWith(quantity: existing.quantity + 1);
    _onChanged();
  }

  void decrease(int productId) {
    final existing = _items[productId];
    if (existing == null) return;

    if (existing.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = existing.copyWith(quantity: existing.quantity - 1);
    }
    _onChanged();
  }

  void remove(int productId) {
    if (_items.remove(productId) != null) _onChanged();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    _onChanged();
  }
}
