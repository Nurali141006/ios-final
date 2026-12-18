import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/formatters.dart';

enum ProductsStatus { initial, loading, success, error }

enum ProductSort {
  recommended('Рекомендуемые'),
  priceAsc('Сначала дешёвые'),
  priceDesc('Сначала дорогие'),
  rating('По рейтингу');

  const ProductSort(this.label);

  final String label;
}

class ProductsProvider extends ChangeNotifier {
  final ApiService _api;

  ProductsProvider({ApiService? api}) : _api = api ?? ApiService();

  List<Product> _products = [];
  ProductsStatus _status = ProductsStatus.initial;
  String? _errorMessage;
  String _searchQuery = '';
  String? _category;
  ProductSort _sort = ProductSort.recommended;

  List<Product> get products => List.unmodifiable(_products);
  ProductsStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get category => _category;
  ProductSort get sort => _sort;

  bool get isLoading => _status == ProductsStatus.loading;

  List<String> get categories {
    int order(String c) {
      final i = ApiService.clothingCategories.indexOf(c);
      return i == -1 ? ApiService.clothingCategories.length : i;
    }

    return {for (final product in _products) product.category}.toList()
      ..sort((a, b) => order(a).compareTo(order(b)));
  }

  List<Product> get visibleProducts {
    final query = _searchQuery.trim().toLowerCase();

    final result = _products.where((product) {
      final matchesCategory =
          _category == null || product.category == _category;
      final matchesQuery =
          query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          categoryLabel(product.category).toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sort) {
      case ProductSort.recommended:
        break;
      case ProductSort.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.rating:
        result.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
    }
    return result;
  }

  void setSearchQuery(String query) {
    if (query == _searchQuery) return;
    _searchQuery = query;
    notifyListeners();
  }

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

  Future<void> loadProducts() async {
    if (isLoading) return;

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
      if (_products.isEmpty) _status = ProductsStatus.error;
    }
    notifyListeners();
  }

  Product? findById(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }
}
