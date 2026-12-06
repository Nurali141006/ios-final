import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_project/models/product.dart';
import 'package:final_project/providers/cart_provider.dart';
import 'package:final_project/services/storage_service.dart';

Product _product(int id, double price) => Product(
  id: id,
  title: 'Product $id',
  price: price,
  description: '',
  category: 'mens-shirts',
  image: '',
  rating: const Rating(rate: 0, count: 0),
);

void main() {
  late CartProvider cart;

  setUp(() => cart = CartProvider());

  test('adding the same product increases quantity, not positions', () {
    final shirt = _product(1, 10);
    cart.add(shirt);
    cart.add(shirt);

    expect(cart.items.length, 1);
    expect(cart.quantityOf(1), 2);
    expect(cart.totalCount, 2);
  });

  test('subtotal sums price * quantity', () {
    cart.add(_product(1, 10));
    cart.add(_product(1, 10));
    cart.add(_product(2, 5.5));

    expect(cart.subtotal, 25.5);
  });

  test('decrease removes item when quantity reaches zero', () {
    cart.add(_product(1, 10));
    cart.decrease(1);

    expect(cart.isEmpty, isTrue);
    expect(cart.quantityOf(1), 0);
  });

  test('cart survives restart (save -> new provider loads it)', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();

    final before = CartProvider(storage: storage);
    before.add(_product(1, 10));
    before.add(_product(1, 10));
    before.add(_product(2, 5.5));

    // «Перезапуск»: новый провайдер читает корзину с диска.
    final after = CartProvider(
      storage: storage,
      initialItems: storage.loadCart(),
    );

    expect(after.quantityOf(1), 2);
    expect(after.quantityOf(2), 1);
    expect(after.subtotal, 25.5);
  });

  test('corrupted data on disk gives an empty cart, not a crash', () async {
    SharedPreferences.setMockInitialValues({'cart_items': 'not json'});
    final storage = await StorageService.create();

    expect(storage.loadCart(), isEmpty);
  });

  test('notifies listeners on change', () {
    var notified = 0;
    cart.addListener(() => notified++);

    cart.add(_product(1, 10));
    cart.remove(1);

    expect(notified, 2);
  });
}
