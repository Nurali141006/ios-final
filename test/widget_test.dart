import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/models/product.dart';

void main() {
  group('Product.fromJson', () {
    // Товар в том виде, как его отдаёт https://dummyjson.com/products
    Map<String, dynamic> json(Object price) => {
      'id': 1,
      'title': 'Jacket',
      'price': price,
      'description': 'Warm jacket',
      'category': 'mens-shirts',
      'thumbnail': 'https://example.com/thumb.webp',
      'images': ['https://example.com/1.webp', 'https://example.com/2.webp'],
      'rating': 4,
      'reviews': [
        {'rating': 5},
        {'rating': 3},
      ],
    };

    test('parses int price as double', () {
      expect(Product.fromJson(json(109)).price, 109.0);
    });

    test('parses double price', () {
      expect(Product.fromJson(json(22.3)).price, 22.3);
    });

    test('parses int rating as double', () {
      expect(Product.fromJson(json(1)).rating.rate, 4.0);
    });

    test('review count = length of reviews list', () {
      expect(Product.fromJson(json(1)).rating.count, 2);
    });

    test('thumbnail goes to image, photos go to gallery', () {
      final product = Product.fromJson(json(1));
      expect(product.image, 'https://example.com/thumb.webp');
      expect(product.gallery.length, 2);
    });

    test('no images -> gallery falls back to thumbnail', () {
      final product = Product.fromJson(json(1)..remove('images'));
      expect(product.gallery, ['https://example.com/thumb.webp']);
    });

    test('toJson -> fromJson keeps data', () {
      final product = Product.fromJson(json(15.99));
      final copy = Product.fromJson(product.toJson());
      expect(copy, product);
      expect(copy.title, product.title);
      expect(copy.price, product.price);
      expect(copy.image, product.image);
      expect(copy.images, product.images);
      expect(copy.rating.rate, product.rating.rate);
      expect(copy.rating.count, product.rating.count);
    });

    test('old cache format (before DummyJSON) still loads', () {
      final product = Product.fromJson({
        'id': 7,
        'title': 'Old',
        'price': 10,
        'description': '',
        'category': "men's clothing",
        'image': 'https://example.com/old.png',
        'rating': {'rate': 3.5, 'count': 12},
      });
      expect(product.image, 'https://example.com/old.png');
      expect(product.rating.rate, 3.5);
    });
  });
}
