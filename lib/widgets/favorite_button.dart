import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';

/// Кнопка-сердечко «в избранное».
/// [onImage] — круглая белая подложка, чтобы сердце было видно поверх фото.
class FavoriteButton extends StatelessWidget {
  final Product product;
  final bool onImage;

  const FavoriteButton({
    super.key,
    required this.product,
    this.onImage = false,
  });

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesProvider, bool>(
      (favorites) => favorites.isFavorite(product.id),
    );

    return IconButton(
      tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
      style: onImage
          ? IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              visualDensity: VisualDensity.compact,
            )
          : null,
      onPressed: () => context.read<FavoritesProvider>().toggle(product),
      // AnimatedSwitcher: при смене иконки сердце «пульсирует».
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          // key нужен, чтобы AnimatedSwitcher понял, что иконка сменилась.
          key: ValueKey(isFavorite),
          color: isFavorite
              ? Colors.redAccent
              : (onImage ? Colors.black54 : null),
          size: onImage ? 20 : null,
        ),
      ),
    );
  }
}
