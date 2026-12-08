import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';

/// Поле поиска с debounce.
///
/// Debounce: не фильтруем список на каждую нажатую букву, а ждём,
/// пока пользователь сделает паузу [debounceDuration]. Каждое новое
/// нажатие отменяет предыдущий таймер, поэтому при быстром наборе
/// «jacket» поиск выполнится один раз, а не шесть.
class SearchField extends StatefulWidget {
  static const Duration debounceDuration = Duration(milliseconds: 400);

  const SearchField({super.key});

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Если вернулись на каталог — в поле остаётся прошлый запрос.
    _controller = TextEditingController(
      text: context.read<ProductsProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    // Без этого таймер может сработать после закрытия экрана.
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(SearchField.debounceDuration, () {
      context.read<ProductsProvider>().setSearchQuery(text);
    });
    // Перерисовать, чтобы показать или скрыть кнопку очистки.
    setState(() {});
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    // Очистку применяем сразу, без ожидания.
    context.read<ProductsProvider>().setSearchQuery('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Поиск товаров',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Очистить',
                icon: const Icon(Icons.close),
                onPressed: _clear,
              ),
        filled: true,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
