import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/formatters.dart';

/// Состояние загрузки каталога. По нему экран решает, что показать:
/// спиннер, список товаров или ошибку с кнопкой Retry.
enum ProductsStatus { initial, loading, success, error }

/// Варианты сортировки. У каждого значения есть подпись для меню.
enum ProductSort {
  recommended('Рекомендуемые'),
  priceAsc('Сначала дешёвые'),
  priceDesc('Сначала дорогие'),
  rating('По рейтингу');

  const ProductSort(this.label);

  final String label;
}

/// Хранит список товаров, состояние загрузки, поиск, фильтр и сортировку.
class ProductsProvider extends ChangeNotifier {
  final ApiService _api;

  ProductsProvider({ApiService? api}) : _api = api ?? ApiService();

  List<Product> _products = [];
  ProductsStatus _status = ProductsStatus.initial;
  String? _errorMessage;
  String _searchQuery = '';
  String? _category; // null — все категории
  ProductSort _sort = ProductSort.recommended;

  // Наружу отдаём только геттеры: менять состояние можно
  // лишь через методы провайдера.
  List<Product> get products => List.unmodifiable(_products);
  ProductsStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get category => _category;
  ProductSort get sort => _sort;

  bool get isLoading => _status == ProductsStatus.loading;

  /// Категории, которые есть в загруженных товарах (для чипов-фильтров),
  /// в порядке из [ApiService.clothingCategories].
  List<String> get categories {
    int order(String c) {
      final i = ApiService.clothingCategories.indexOf(c);
      return i == -1 ? ApiService.clothingCategories.length : i;
    }

    return {for (final product in _products) product.category}.toList()
      ..sort((a, b) => order(a).compareTo(order(b)));
  }

  /// Товары с учётом поиска, категории и сортировки — их показывает каталог.
  List<Product> get visibleProducts {
    final query = _searchQuery.trim().toLowerCase();

    final result = _products.where((product) {
      final matchesCategory =
          _category == null || product.category == _category;
      final matchesQuery =
          query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          // Ищем и по русской подписи: «платья» найдёт womens-dresses.
          categoryLabel(product.category).toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sort) {
      case ProductSort.recommended:
        break; // порядок как в API
      case ProductSort.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.rating:
        result.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
    }
    return result;
  }

  /// Задаёт строку поиска. Вызывается из поля поиска уже ПОСЛЕ debounce,
  /// поэтому список не пересчитывается на каждую букву.
  void setSearchQuery(String query) {
    if (query == _searchQuery) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// null — показать все категории.
  void setCategory(String? category) {
    if (category == _category) return;
    _category = category;
    notifyListeners();
  }

  void setSort(ProductSort sort) {
    if (sort == _sort) return;
    _sort = sort;
    notifyListeners();
  }

  /// Загружает товары. Используется и при первом открытии,
  /// и для кнопки Retry, и для Pull-to-Refresh.
  Future<void> loadProducts() async {
    // Защита от повторного запуска, пока предыдущий не закончился.
    if (isLoading) return;

    // Если товары уже есть (Pull-to-Refresh), не прячем их за спиннером —
    // у RefreshIndicator свой индикатор.
    if (_products.isEmpty) {
      _status = ProductsStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _products = await _api.fetchProducts();
      _status = ProductsStatus.success;
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      // При неудачном обновлении оставляем старый список на экране.
      if (_products.isEmpty) _status = ProductsStatus.error;
    }
    notifyListeners();
  }

  /// Поиск товара по id (для экрана товара и deep link).
  Product? findById(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }
}
