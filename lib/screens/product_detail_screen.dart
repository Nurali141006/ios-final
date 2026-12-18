import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/cart_promotion.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/products_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_gallery.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/rating_view.dart';

class ProductDetailScreen extends StatelessWidget {
  final int? productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductsProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final id = productId;

    final product = id == null
        ? null
        : provider.findById(id) ?? favorites.findById(id);

    if (product != null) return _ProductDetailView(product: product);

    final Widget body = switch (provider.status) {
      ProductsStatus.initial || ProductsStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),
      ProductsStatus.error => ErrorView(
        message: provider.errorMessage ?? 'Что-то пошло не так.',
        onRetry: () => context.read<ProductsProvider>().loadProducts(),
      ),
      ProductsStatus.success => EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Товар не найден',
        subtitle: 'Возможно, ссылка устарела',
        actionLabel: 'В каталог',
        onAction: () => context.go('/'),
      ),
    };

    return Scaffold(appBar: AppBar(), body: body);
  }
}

class _ProductDetailView extends StatelessWidget {
  final Product product;

  const _ProductDetailView({required this.product});

  static const double _wideBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ProductGallery(product: product),
    );

    return Scaffold(
      appBar: AppBar(actions: [FavoriteButton(product: product)]),
      bottomNavigationBar: _AddToCartBar(product: product),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= _wideBreakpoint) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: image,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _ProductInfo(product: product),
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(aspectRatio: 1, child: image),
                const SizedBox(height: 20),
                _ProductInfo(product: product),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AddToCartBar extends StatelessWidget {
  final Product product;

  const _AddToCartBar({required this.product});

  @override
  Widget build(BuildContext context) {
    final quantity = context.select<CartProvider, int>(
      (cart) => cart.quantityOf(product.id),
    );
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: quantity == 0
              ? FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => context.read<CartProvider>().add(product),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('В корзину'),
                )
              : Row(
                  children: [
                    QuantityStepper(
                      quantity: quantity,
                      onIncrease: () =>
                          context.read<CartProvider>().add(product),
                      onDecrease: () =>
                          context.read<CartProvider>().decrease(product.id),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => context.go('/cart'),
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: const Text('Корзина'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final Product product;

  const _ProductInfo({required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const n = CartPromotion.unitsPerFreeItem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            categoryLabel(product.category),
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              formatPrice(product.price),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            RatingView(rating: product.rating, large: true),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(Icons.redeem, color: scheme.onTertiaryContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Купи $n — плати за ${n - 1}: самый дешёвый товар '
                  'в корзине бесплатно',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Описание',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
