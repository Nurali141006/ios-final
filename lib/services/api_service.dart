import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Ошибка при работе с API. Текст [message] можно показывать пользователю.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com';

  /// Категории DummyJSON, которые показываем в магазине одежды.
  /// Порядок здесь = порядок чипов в каталоге.
  static const List<String> clothingCategories = [
    'mens-shirts',
    'tops',
    'womens-dresses',
    'mens-shoes',
    'womens-shoes',
    'womens-bags',
  ];

  /// Поля, которые нужны приложению. Без `select` API вернёт ещё
  /// габариты, штрихкоды и т.п. — лишние килобайты.
  static const String _fields =
      'title,price,description,category,rating,reviews,thumbnail,images';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<String> login(String username, String password) async {
    final uri = Uri.parse('$_baseUrl/auth/login');

    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('Сервер не отвечает. Попробуйте ещё раз.');
    } catch (_) {
      throw const ApiException('Нет подключения к интернету.');
    }

    if (response.statusCode == 401 || response.statusCode == 400) {
      throw const ApiException('Неверный логин или пароль.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Ошибка сервера (${response.statusCode}).');
    }

    try {
      // DummyJSON отдаёт токен в поле accessToken.
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['accessToken'] as String;
    } catch (_) {
      throw const ApiException('Не удалось прочитать ответ сервера.');
    }
  }

  Future<List<Product>> fetchProducts() async {
    // limit=0 — все товары одним запросом (их около 200),
    // дальше оставляем только одежду.
    final uri = Uri.parse('$_baseUrl/products?limit=0&select=$_fields');

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('Сервер не отвечает. Попробуйте ещё раз.');
    } catch (_) {
      throw const ApiException('Нет подключения к интернету.');
    }

    if (response.statusCode != 200) {
      throw ApiException('Ошибка сервера (${response.statusCode}).');
    }

    try {
      // Ответ: {"products": [...], "total": 194, "skip": 0, "limit": 194}
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final items = data['products'] as List<dynamic>;
      return items
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .where((product) => clothingCategories.contains(product.category))
          .toList();
    } catch (_) {
      throw const ApiException('Не удалось прочитать ответ сервера.');
    }
  }
}
