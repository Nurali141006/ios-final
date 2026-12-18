import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductImage extends StatelessWidget {
  final Product product;
  final EdgeInsetsGeometry padding;

  final String? imageUrl;

  final bool hero;

  const ProductImage({
    super.key,
    required this.product,
    this.padding = const EdgeInsets.all(8),
    this.imageUrl,
    this.hero = true,
  });

  static String heroTag(int productId) => 'product-image-$productId';

  @override
  Widget build(BuildContext context) {
    final picture = Container(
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
