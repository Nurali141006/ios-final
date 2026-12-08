import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_card.dart';

/// Сетка карточек для CustomScrollView. Используется в каталоге и избранном.
class ProductSliverGrid extends StatelessWidget {
  final List<Product> products;
  final void Function(Product product) onProductTap;

  const ProductSliverGrid({
    super.key,
    required this.products,
    required this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      sliver: SliverGrid.builder(
        // Ширина карточки не больше 240 px: на телефоне 2 колонки,
        // на планшете или в альбомной ориентации — больше.
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.56,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            onTap: () => onProductTap(product),
          );
        },
      ),
    );
  }
}
