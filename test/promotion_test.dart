import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/models/cart_item.dart';
import 'package:final_project/models/cart_promotion.dart';
import 'package:final_project/models/product.dart';
import 'package:final_project/providers/cart_provider.dart';
import 'package:final_project/utils/formatters.dart';

Product _product(int id, double price) => Product(
  id: id,
  title: 'Product $id',
  price: price,
  description: '',
  category: 'mens-shirts',
  image: '',
  rating: const Rating(rate: 0, count: 0),
);

CartItem _item(int id, double price, int quantity) =>
    CartItem(product: _product(id, price), quantity: quantity);

void main() {
  group('CartPromotion «Купи 5 — плати за 4»', () {
    test('4 items — no discount, 1 more to gift', () {
      final promo = CartPromotion.calculate([_item(1, 10, 4)]);

      expect(promo.freeUnits, 0);
      expect(promo.discount, 0);
      expect(promo.unitsToNextFree, 1);
    });

    test('5 items — the cheapest one is free', () {
      final promo = CartPromotion.calculate([
        _item(1, 50, 2), // 2 × $50
        _item(2, 10, 1), // 1 × $10 — самый дешёвый
        _item(3, 30, 2), // 2 × $30
      ]);

      expect(promo.freeUnits, 1);
      expect(promo.discount, 10);
      expect(promo.freeUnitsOf(2), 1);
      expect(promo.freeUnitsOf(1), 0);
    });

    test('10 items — two cheapest units are free', () {
      final promo = CartPromotion.calculate([
        _item(1, 20, 1),
        _item(2, 5, 3), // три самые дешёвые штуки, бесплатны две
        _item(3, 40, 6),
      ]);

      expect(promo.freeUnits, 2);
      expect(promo.discount, 10);
      expect(promo.freeUnitsOf(2), 2);
    });

    test('progress to next gift', () {
      final promo = CartPromotion.calculate([_item(1, 10, 7)]);

      expect(promo.freeUnits, 1);
      expect(promo.unitsToNextFree, 3);
      expect(promo.progressToNextFree, closeTo(0.4, 1e-9));
    });
  });

  test('CartProvider total = subtotal - discount', () {
    final cart = CartProvider();
    final cheap = _product(1, 10);
    final expensive = _product(2, 100);

    for (var i = 0; i < 4; i++) {
      cart.add(expensive);
    }
    expect(cart.discount, 0);

    cart.add(cheap); // пятый товар — самый дешёвый, он и бесплатный

    expect(cart.subtotal, 410);
    expect(cart.discount, 10);
    expect(cart.total, 400);
  });

  test('Russian plural forms', () {
    expect(itemsCount(1), '1 товар');
    expect(itemsCount(3), '3 товара');
    expect(itemsCount(5), '5 товаров');
    expect(itemsCount(11), '11 товаров');
    expect(itemsCount(22), '22 товара');
  });
}
