import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_project/models/product.dart';
import 'package:final_project/providers/favorites_provider.dart';
import 'package:final_project/services/storage_service.dart';

Product _product(int id) => Product(
  id: id,
  title: 'Product $id',
  price: 10,
  description: '',
  category: 'womens-dresses',
  image: '',
  rating: const Rating(rate: 4, count: 1),
);

void main() {
  test('toggle adds and removes', () {
    final favorites = FavoritesProvider();

    favorites.toggle(_product(1));
    expect(favorites.isFavorite(1), isTrue);
    expect(favorites.count, 1);

    favorites.toggle(_product(1));
    expect(favorites.isFavorite(1), isFalse);
    expect(favorites.count, 0);
  });

  test('favorites survive restart', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();

    FavoritesProvider(storage: storage)
      ..toggle(_product(1))
      ..toggle(_product(2));

    final restored = FavoritesProvider(
      storage: storage,
      initialItems: storage.loadFavorites(),
    );

    expect(restored.count, 2);
    expect(restored.findById(2)?.title, 'Product 2');
  });
}
