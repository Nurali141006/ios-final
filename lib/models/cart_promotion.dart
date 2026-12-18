import 'cart_item.dart';

class CartPromotion {
  static const int unitsPerFreeItem = 5;

  final Map<int, int> _freeUnitsByProduct;

  final double discount;

  final int totalUnits;

  const CartPromotion._(
    this._freeUnitsByProduct,
    this.discount,
    this.totalUnits,
  );

  static const CartPromotion empty = CartPromotion._({}, 0, 0);

  factory CartPromotion.calculate(Iterable<CartItem> items) {
    final units = [
      for (final item in items)
        for (var i = 0; i < item.quantity; i++) item.product,
    ];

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

  int get freeUnits => totalUnits ~/ unitsPerFreeItem;

  int freeUnitsOf(int productId) => _freeUnitsByProduct[productId] ?? 0;

  int get unitsToNextFree => unitsPerFreeItem - totalUnits % unitsPerFreeItem;

  double get progressToNextFree =>
      (totalUnits % unitsPerFreeItem) / unitsPerFreeItem;
}
