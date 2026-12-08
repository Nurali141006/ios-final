import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_sliver_grid.dart';

/// Избранные товары. Хранятся на диске, поэтому доступны и без интернета.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Избранное')),
      body: favorites.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border,
              title: 'Здесь пока пусто',
              subtitle: 'Нажмите ♡ на товаре, чтобы сохранить его',
              actionLabel: 'В каталог',
              onAction: () => context.go('/'),
            )
          : CustomScrollView(
              slivers: [
                ProductSliverGrid(
                  products: favorites,
                  // Товар открывается внутри вкладки «Избранное».
                  onProductTap: (product) =>
                      context.push('/favorites/product/${product.id}'),
                ),
              ],
            ),
    );
  }
}
