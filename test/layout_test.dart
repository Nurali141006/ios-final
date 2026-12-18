import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/models/product.dart';
import 'package:final_project/providers/cart_provider.dart';

import 'helpers/test_app.dart';

const _screens = [
  '/',
  '/product/1',
  '/cart',
  '/favorites',
  '/profile',
  '/login',
];

const _sizes = {
  'small phone 320×568': Size(320, 568),
  'landscape 568×320': Size(568, 320),
  'tablet 1024×768': Size(1024, 768),
};

CartProvider _filledCart() {
  final cart = CartProvider();
  const product = Product(
    id: 2,
    title: 'Summer Dress',
    price: 1234.99,
    description: '',
    category: 'womens-dresses',
    image: '',
    rating: Rating(rate: 3.9, count: 120),
  );
  for (var i = 0; i < 6; i++) {
    cart.add(product);
  }
  return cart;
}

void main() {
  for (final MapEntry(key: sizeName, value: size) in _sizes.entries) {
    for (final screen in _screens) {
      for (final textScale in [1.0, 1.3]) {
        testWidgets('$screen fits on $sizeName, text ×$textScale', (
          tester,
        ) async {
          tester.view.physicalSize = size * 3;
          tester.view.devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await pumpTestApp(tester, screen, cart: _filledCart());

          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
