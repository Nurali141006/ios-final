import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../utils/formatters.dart';
import 'favorite_button.dart';
import 'product_image.dart';
import 'rating_view.dart';

/// Карточка товара в сетке: фото с сердечком, название, рейтинг,
/// цена и кнопка быстрого добавления в корзину.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Expanded: фото занимает всё место, оставшееся после текста.
            // Поэтому карточка не переполняется при любой ширине экрана.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ProductImage(product: product),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: FavoriteButton(product: product, onImage: true),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    // Длинные названия обрезаем, а не растягиваем карточку.
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  RatingView(rating: product.rating),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        // FittedBox: длинная цена уменьшится, а не вылезет.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatPrice(product.price),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      _QuickAddButton(product: product),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Кнопка «+ в корзину» на карточке. Показывает, сколько штук уже в корзине.
class _QuickAddButton extends StatelessWidget {
  final Product product;

  const _QuickAddButton({required this.product});

  void _add(BuildContext context) {
    context.read<CartProvider>().add(product);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('«${product.title}» в корзине'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Корзина',
          onPressed: () => context.go('/cart'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quantity = context.select<CartProvider, int>(
      (cart) => cart.quantityOf(product.id),
    );

    return Badge(
      isLabelVisible: quantity > 0,
      label: Text('$quantity'),
      offset: const Offset(-2, 2),
      child: IconButton.filledTonal(
        tooltip: 'В корзину',
        visualDensity: VisualDensity.compact,
        onPressed: () => _add(context),
        icon: const Icon(Icons.add_shopping_cart, size: 20),
      ),
    );
  }
}
