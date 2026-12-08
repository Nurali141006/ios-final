import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:final_project/providers/auth_provider.dart';
import 'package:final_project/providers/cart_provider.dart';
import 'package:final_project/providers/favorites_provider.dart';
import 'package:final_project/providers/products_provider.dart';
import 'package:final_project/providers/theme_provider.dart';
import 'package:final_project/router/app_router.dart';
import 'package:final_project/services/api_service.dart';
import 'package:final_project/theme/app_theme.dart';

/// Фейковый сервер: вместо интернета сразу отвечает тремя товарами
/// в формате DummyJSON: {"products": [...]}.
final fakeClient = MockClient((request) async {
  return http.Response(
    jsonEncode({
      'products': [
        {
          'id': 1,
          'title': 'Test Jacket With A Very Long Name For Overflow Check',
          'price': 50,
          'description': 'Warm',
          'category': 'mens-shirts',
          'thumbnail': '',
          'images': ['', ''],
          'rating': 4.5,
          'reviews': [{}, {}, {}],
        },
        {
          'id': 2,
          'title': 'Summer Dress',
          'price': 1234.99,
          'description': 'Light',
          'category': 'womens-dresses',
          'thumbnail': '',
          'rating': 3.9,
          'reviews': [{}],
        },
        {
          'id': 5,
          'title': 'Ring',
          'price': 10.5,
          'description': 'Not clothing',
          'category': 'womens-jewellery',
          'thumbnail': '',
          'rating': 4,
        },
      ],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
});

/// Запускает приложение с фейковым API на адресе [location].
/// [cart] — можно передать заранее заполненную корзину.
Future<void> pumpTestApp(
  WidgetTester tester,
  String location, {
  CartProvider? cart,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  // Новый роутер на каждый тест, чтобы состояние не переходило между тестами.
  final router = createRouter(initialLocation: location);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              ProductsProvider(api: ApiService(client: fakeClient))
                ..loadProducts(),
        ),
        ChangeNotifierProvider(create: (_) => cart ?? CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(api: ApiService(client: fakeClient)),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
      ),
    ),
  );
  await settle(tester);
}

/// Несколько кадров: дождаться ответа фейкового API и перестройки.
/// (pumpAndSettle не подходит — спиннеры крутятся бесконечно.)
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
