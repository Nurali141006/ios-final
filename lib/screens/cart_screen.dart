import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/promo_progress_card.dart';
import '../widgets/quantity_stepper.dart';

/// Экран корзины: прогресс акции, позиции, итоги и оформление заказа.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context) async {
    final auth = context.read<AuthProvider>();

    // Оформить заказ может только вошедший пользователь.
    // push возвращает Future, который завершится, когда экран входа закроется.
    if (!auth.isLoggedIn) {
      await context.push('/login');
      // Вернулись без входа (нажали «Назад») — ничего не делаем.
      if (!context.mounted || !auth.isLoggedIn) return;
    }

    final cart = context.read<CartProvider>();
    final total = cart.total;
    final saved = cart.discount;
    cart.clear();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, size: 56, color: Colors.green),
        title: const Text('Заказ оформлен!'),
        content: Text(
          '${auth.username}, спасибо за покупку!\n'
          'Сумма заказа: ${formatPrice(total)}'
          '${saved > 0 ? '\nСэкономлено по акции: ${formatPrice(saved)}' : ''}',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Отлично'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Очистить корзину?'),
        content: const Text('Все товары будут удалены из корзины.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<CartProvider>().clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Корзина'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Очистить',
              onPressed: () => _confirmClear(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Корзина пуста',
              subtitle:
                  'Добавьте товары из каталога — '
                  'а каждый 5-й получите бесплатно',
              actionLabel: 'В каталог',
              onAction: () => context.go('/'),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                PromoProgressCard(promotion: cart.promotion),
                const SizedBox(height: 16),
                for (final item in cart.items) ...[
                  _CartItemTile(
                    item: item,
                    freeUnits: cart.promotion.freeUnitsOf(item.product.id),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                _SummaryCard(cart: cart),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : _CheckoutBar(cart: cart, onCheckout: () => _checkout(context)),
    );
  }
}

/// Позиция корзины. Свайп влево удаляет её.
class _CartItemTile extends StatelessWidget {
  final CartItem item;
  final int freeUnits;

  const _CartItemTile({required this.item, required this.freeUnits});

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final paidTotal = product.price * (item.quantity - freeUnits);

    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => context.read<CartProvider>().remove(product.id),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 80,
                  height: 80,
                  color: Colors.white,
                  padding: const EdgeInsets.all(6),
                  child: Image.network(
                    product.image,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Expanded: текст берёт оставшуюся ширину и переносится,
              // а не выталкивает кнопки за край экрана.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatPrice(product.price)} / шт.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (freeUnits > 0) ...[
                      const SizedBox(height: 6),
                      _GiftLabel(freeUnits: freeUnits),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        QuantityStepper(
                          quantity: item.quantity,
                          onIncrease: () =>
                              context.read<CartProvider>().add(product),
                          onDecrease: () =>
                              context.read<CartProvider>().decrease(product.id),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _LinePrice(
                            fullPrice: item.totalPrice,
                            paidPrice: paidTotal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Метка «N шт. в подарок».
class _GiftLabel extends StatelessWidget {
  final int freeUnits;

  const _GiftLabel({required this.freeUnits});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.redeem, size: 14, color: scheme.onTertiaryContainer),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$freeUnits шт. в подарок',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onTertiaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Цена позиции. Если есть подарок — старая цена зачёркнута.
class _LinePrice extends StatelessWidget {
  final double fullPrice;
  final double paidPrice;

  const _LinePrice({required this.fullPrice, required this.paidPrice});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDiscount = paidPrice < fullPrice;

    // FittedBox: на узком экране цена уменьшится, а не вылезет за край.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (hasDiscount)
            Text(
              formatPrice(fullPrice),
              style: theme.textTheme.bodySmall?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          Text(
            formatPrice(paidPrice),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Подробные итоги: товары, скидка, к оплате.
class _SummaryCard extends StatelessWidget {
  final CartProvider cart;

  const _SummaryCard({required this.cart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryRow(
              label: 'Товары, ${cart.totalCount} шт.',
              value: formatPrice(cart.subtotal),
            ),
            if (cart.discount > 0) ...[
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Скидка по акции',
                value: '−${formatPrice(cart.discount)}',
                valueColor: Colors.green.shade600,
              ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            _SummaryRow(
              label: 'К оплате',
              value: formatPrice(cart.total),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final TextStyle? style;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyMedium;

    return Row(
      children: [
        Expanded(child: Text(label, style: base)),
        Text(
          value,
          style: base?.copyWith(color: valueColor, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Нижняя панель: сумма к оплате и кнопка «Оформить».
class _CheckoutBar extends StatelessWidget {
  final CartProvider cart;
  final VoidCallback onCheckout;

  const _CheckoutBar({required this.cart, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('К оплате', style: theme.textTheme.labelMedium),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatPrice(cart.total),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: onCheckout,
                icon: const Icon(Icons.lock_outline, size: 18),
                label: const Text('Оформить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
