import 'package:flutter/material.dart';

/// Кнопки «− количество +». Сам ничего не хранит:
/// количество и действия приходят снаружи (из CartProvider).
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          visualDensity: VisualDensity.compact,
          tooltip: 'Меньше',
          onPressed: onDecrease,
          icon: Icon(quantity <= 1 ? Icons.delete_outline : Icons.remove),
        ),
        // Минимальная ширина, чтобы кнопки не прыгали при смене 9 → 10.
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 32),
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton.outlined(
          visualDensity: VisualDensity.compact,
          tooltip: 'Больше',
          onPressed: onIncrease,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
