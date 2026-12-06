import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/cart_promotion.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

/// Корзина — общее состояние для всех экранов.
/// Любое изменение вызывает notifyListeners(), и все экраны,
/// которые следят за корзиной (значок в нижней навигации, карточки,
/// экран товара, экран корзины), перестраиваются одновременно.
class CartProvider extends ChangeNotifier {
  // Ключ — id товара. Так быстро находим позицию и не дублируем товар.
  // Обычный Map в Dart сохраняет порядок добавления.
  final Map<int, CartItem> _items = {};

  // Может быть null — например, в тестах корзина работает без диска.
  final StorageService? _storage;

  // Расчёт акции храним готовым и пересчитываем только при изменении корзины,
  // а не при каждом обращении из build().
  CartPromotion _promotion = CartPromotion.empty;

  /// [initialItems] — корзина, прочитанная с диска при запуске.
  /// `this._storage` в именованном параметре: снаружи он называется
  /// `storage:`, а значение сразу записывается в приватное поле.
  CartProvider({this._storage, List<CartItem> initialItems = const []}) {
    for (final item in initialItems) {
      _items[item.product.id] = item;
    }
    _promotion = CartPromotion.calculate(_items.values);
  }

  /// Вызывается после каждого изменения: пересчитывает акцию,
  /// обновляет экраны и сохраняет корзину на диск.
  void _onChanged() {
    _promotion = CartPromotion.calculate(_items.values);
    notifyListeners();
    _storage?.saveCart(items);
  }

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  /// Общее количество штук — показывается на значке корзины.
  int get totalCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  /// Акция «Купи 5 — плати за 4».
  CartPromotion get promotion => _promotion;

  /// Сумма без скидки.
  double get subtotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Скидка по акции.
  double get discount => _promotion.discount;

  /// К оплате.
  double get total => subtotal - discount;

  /// Сколько штук этого товара уже в корзине (0, если нет).
  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  /// Добавляет одну штуку товара.
  void add(Product product) {
    final existing = _items[product.id];
    _items[product.id] = existing == null
        ? CartItem(product: product)
        : existing.copyWith(quantity: existing.quantity + 1);
    _onChanged();
  }

  /// Убирает одну штуку. Если была последняя — позиция удаляется.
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

  /// Полностью удаляет позицию из корзины.
  void remove(int productId) {
    if (_items.remove(productId) != null) _onChanged();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    _onChanged();
  }
}
