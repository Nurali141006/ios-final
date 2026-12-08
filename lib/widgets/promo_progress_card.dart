import 'package:flutter/material.dart';

import '../models/cart_promotion.dart';
import '../utils/formatters.dart';

/// Карточка в корзине: сколько осталось до бесплатного товара
/// и сколько уже сэкономлено.
class PromoProgressCard extends StatelessWidget {
  final CartPromotion promotion;

  const PromoProgressCard({super.key, required this.promotion});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final left = promotion.unitsToNextFree;
    final hasGift = promotion.freeUnits > 0;

    final title = hasGift
        ? 'Акция применена: ${itemsCount(promotion.freeUnits)} бесплатно'
        : 'До подарка ещё ${itemsCount(left)}';
    final subtitle = hasGift
        ? 'Вы экономите ${formatPrice(promotion.discount)}. '
              'Ещё ${itemsCount(left)} — и следующий подарок.'
        : 'Добавьте ${itemsCount(left)}, и самый дешёвый товар '
              'в корзине станет бесплатным.';

    return Card(
      color: hasGift ? scheme.tertiaryContainer : scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  hasGift ? Icons.celebration : Icons.redeem,
                  color: hasGift
                      ? scheme.onTertiaryContainer
                      : scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: hasGift
                          ? scheme.onTertiaryContainer
                          : scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            // Полоска прогресса до следующего подарка.
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: promotion.progressToNextFree,
                minHeight: 8,
                backgroundColor: scheme.surface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
