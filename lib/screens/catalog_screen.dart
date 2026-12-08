import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/product_sliver_grid.dart';
import '../widgets/promo_banner.dart';
import '../widgets/search_field.dart';

/// Главный экран: каталог товаров.
/// Показывает одно из трёх состояний: загрузка → список → ошибка с Retry.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch в build: экран перестраивается при каждом notifyListeners().
    final provider = context.watch<ProductsProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_bag, color: scheme.primary),
            const SizedBox(width: 8),
            // Flexible: на узком экране с крупным шрифтом заголовок
            // обрежется многоточием, а не вылезет за край.
            const Flexible(
              child: Text('Clothing Store', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: switch (provider.status) {
        ProductsStatus.initial || ProductsStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        ProductsStatus.error => ErrorView(
          message: provider.errorMessage ?? 'Что-то пошло не так.',
          // read в обработчике: нам нужен только вызов метода, без подписки.
          onRetry: () => context.read<ProductsProvider>().loadProducts(),
        ),
        ProductsStatus.success => _CatalogContent(provider: provider),
      },
    );
  }
}

/// Содержимое каталога: поиск, баннер, фильтры, сортировка и сетка.
/// Всё в одном CustomScrollView — прокручивается целиком, поэтому
/// даже на маленьком экране в альбомной ориентации нет overflow.
class _CatalogContent extends StatelessWidget {
  final ProductsProvider provider;

  const _CatalogContent({required this.provider});

  Future<void> _onRefresh(BuildContext context) async {
    final products = context.read<ProductsProvider>();
    await products.loadProducts();

    // Если обновление не удалось, список остаётся, а ошибку показываем снизу.
    if (!context.mounted || products.errorMessage == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(products.errorMessage!)));
  }

  @override
  Widget build(BuildContext context) {
    final products = provider.visibleProducts;
    final isSearching = provider.searchQuery.trim().isNotEmpty;

    return RefreshIndicator(
      onRefresh: () => _onRefresh(context),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Прокрутка списка прячет клавиатуру.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverToBoxAdapter(child: SearchField()),
          ),
          // Во время поиска баннер скрываем, чтобы результаты были выше.
          if (!isSearching)
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(child: PromoBanner()),
            ),
          SliverToBoxAdapter(child: _CategoryChips(provider: provider)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
            sliver: SliverToBoxAdapter(
              child: _SortRow(provider: provider, count: products.length),
            ),
          ),
          if (products.isEmpty)
            // Занимает оставшуюся высоту, чтобы заглушка была по центру.
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Ничего не найдено',
                subtitle: isSearching
                    ? 'По запросу «${provider.searchQuery.trim()}» товаров нет'
                    : 'В этой категории пока нет товаров',
              ),
            )
          else
            ProductSliverGrid(
              products: products,
              onProductTap: (product) => context.push('/product/${product.id}'),
            ),
        ],
      ),
    );
  }
}

/// Чипы категорий: Все / Рубашки / Топы / Платья / ...
class _CategoryChips extends StatelessWidget {
  final ProductsProvider provider;

  const _CategoryChips({required this.provider});

  @override
  Widget build(BuildContext context) {
    final selected = provider.category;

    // Горизонтальная прокрутка: если чипов много, они не вылезут за экран.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Все'),
            selected: selected == null,
            onSelected: (_) =>
                context.read<ProductsProvider>().setCategory(null),
          ),
          for (final category in provider.categories) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(categoryLabel(category)),
              selected: selected == category,
              onSelected: (_) =>
                  context.read<ProductsProvider>().setCategory(category),
            ),
          ],
        ],
      ),
    );
  }
}

/// Строка «N товаров» + меню сортировки.
class _SortRow extends StatelessWidget {
  final ProductsProvider provider;
  final int count;

  const _SortRow({required this.provider, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            itemsCount(count),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        PopupMenuButton<ProductSort>(
          tooltip: 'Сортировка',
          initialValue: provider.sort,
          onSelected: (sort) => context.read<ProductsProvider>().setSort(sort),
          itemBuilder: (context) => [
            for (final sort in ProductSort.values)
              PopupMenuItem(value: sort, child: Text(sort.label)),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  provider.sort.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
