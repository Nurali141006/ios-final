import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:final_project/providers/products_provider.dart';
import 'package:final_project/services/api_service.dart';
import 'package:final_project/widgets/search_field.dart';

Map<String, dynamic> _json(int id, String title, String category) => {
  'id': id,
  'title': title,
  'price': 10,
  'description': '',
  'category': category,
  'thumbnail': '',
  'rating': 4,
};

Future<ProductsProvider> _loadedProvider() async {
  final client = MockClient(
    (_) async => http.Response(
      jsonEncode({
        'products': [
          _json(1, 'Winter Jacket', 'tops'),
          _json(2, 'Cotton T-Shirt', 'tops'),
          _json(3, 'Rain Jacket', 'womens-dresses'),
        ],
      }),
      200,
    ),
  );
  final provider = ProductsProvider(api: ApiService(client: client));
  await provider.loadProducts();
  return provider;
}

void main() {
  test('search is case-insensitive and matches title', () async {
    final provider = await _loadedProvider();

    provider.setSearchQuery('JACKET');

    expect(provider.visibleProducts.map((p) => p.id), [1, 3]);
  });

  test('search matches category', () async {
    final provider = await _loadedProvider();

    provider.setSearchQuery('women');

    expect(provider.visibleProducts.map((p) => p.id), [3]);
  });

  test('search matches Russian category label', () async {
    final provider = await _loadedProvider();

    provider.setSearchQuery('платья');

    expect(provider.visibleProducts.map((p) => p.id), [3]);
  });

  test('empty query shows all products', () async {
    final provider = await _loadedProvider();

    provider.setSearchQuery('jacket');
    provider.setSearchQuery('   ');

    expect(provider.visibleProducts.length, 3);
  });

  testWidgets('search waits for debounce before filtering', (tester) async {
    final provider = await _loadedProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: Scaffold(body: SearchField())),
      ),
    );

    await tester.enterText(find.byType(TextField), 'shirt');

    // Пауза ещё не прошла — фильтр не применён.
    await tester.pump(const Duration(milliseconds: 200));
    expect(provider.searchQuery, '');

    // После debounce-задержки запрос попал в провайдер.
    await tester.pump(SearchField.debounceDuration);
    expect(provider.searchQuery, 'shirt');
    expect(provider.visibleProducts.map((p) => p.id), [2]);
  });
}
