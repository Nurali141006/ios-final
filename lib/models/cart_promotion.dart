import 'cart_item.dart';

/// Акция «Купи 5 — плати за 4».
///
/// На каждые [unitsPerFreeItem] штук в корзине одна штука бесплатна,
/// причём бесплатными становятся САМЫЕ ДЕШЁВЫЕ штуки.
/// 5 штук → 1 бесплатно, 10 штук → 2 бесплатно, 4 штуки → 0.
///
/// Класс не зависит от Flutter — только расчёт, поэтому легко тестируется.
class CartPromotion {
  static const int unitsPerFreeItem = 5;

  /// id товара → сколько его штук бесплатно.
  final Map<int, int> _freeUnitsByProduct;

  /// Сумма скидки.
  final double discount;

  /// Всего штук в корзине.
  final int totalUnits;

  const CartPromotion._(
    this._freeUnitsByProduct,
    this.discount,
    this.totalUnits,
  );

  static const CartPromotion empty = CartPromotion._({}, 0, 0);

  factory CartPromotion.calculate(Iterable<CartItem> items) {
    // Раскладываем корзину на отдельные штуки:
    // «футболка × 2» → [футболка, футболка].
    final units = [
      for (final item in items)
        for (var i = 0; i < item.quantity; i++) item.product,
    ];

    // Сначала самые дешёвые — они и станут бесплатными.
    units.sort((a, b) => a.price.compareTo(b.price));

    final freeCount = units.length ~/ unitsPerFreeItem;
    final freeByProduct = <int, int>{};
    var discount = 0.0;

    for (final product in units.take(freeCount)) {
      freeByProduct.update(product.id, (n) => n + 1, ifAbsent: () => 1);
      discount += product.price;
    }

    return CartPromotion._(freeByProduct, discount, units.length);
  }

  /// Сколько штук бесплатно во всей корзине.
  int get freeUnits => totalUnits ~/ unitsPerFreeItem;

  /// Сколько штук этого товара бесплатно.
  int freeUnitsOf(int productId) => _freeUnitsByProduct[productId] ?? 0;

  /// Сколько ещё добавить, чтобы получить следующий подарок (1..5).
  int get unitsToNextFree => unitsPerFreeItem - totalUnits % unitsPerFreeItem;

  /// Прогресс до следующего подарка от 0.0 до 1.0 — для полоски.
  double get progressToNextFree =>
      (totalUnits % unitsPerFreeItem) / unitsPerFreeItem;
}
