import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/formatters.dart';

/// Рейтинг: ★ 4.1 (259)
class RatingView extends StatelessWidget {
  final Rating rating;
  final bool large;

  const RatingView({super.key, required this.rating, this.large = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = large ? theme.textTheme.bodyLarge : theme.textTheme.bodySmall;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: Colors.amber, size: large ? 22 : 16),
        const SizedBox(width: 2),
        Text(
          rating.rate.toStringAsFixed(1),
          style: style?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        // Flexible: в узкой карточке число отзывов обрежется, а не вылезет.
        Flexible(
          child: Text(
            large
                ? '(${rating.count} ${plural(rating.count, 'отзыв', 'отзыва', 'отзывов')})'
                : '(${rating.count})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
