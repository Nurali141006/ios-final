import 'package:flutter/material.dart';

import '../models/product.dart';

/// Картинка товара, обёрнутая в Hero.
/// Используется и в карточке каталога, и на экране товара — одинаковый
/// [heroTag] на обоих экранах связывает их, и Flutter анимирует перелёт.
class ProductImage extends StatelessWidget {
  final Product product;
  final EdgeInsetsGeometry padding;

  /// Какую картинку показать. По умолчанию — превью товара.
  final String? imageUrl;

  /// false — без Hero (для 2-го, 3-го… фото в карусели: Hero с одним
  /// тегом может быть на экране только один).
  final bool hero;

  const ProductImage({
    super.key,
    required this.product,
    this.padding = const EdgeInsets.all(8),
    this.imageUrl,
    this.hero = true,
  });

  /// Тег должен быть уникальным на экране, поэтому строим его из id.
  static String heroTag(int productId) => 'product-image-$productId';

  @override
  Widget build(BuildContext context) {
    final picture = Container(
      // Картинки в API на белом фоне — оставляем белый и в тёмной теме.
      color: Colors.white,
      padding: padding,
      child: Image.network(
        imageUrl ?? product.image,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
        ),
      ),
    );

    if (!hero) return picture;
    return Hero(tag: heroTag(product.id), child: picture);
  }
}
