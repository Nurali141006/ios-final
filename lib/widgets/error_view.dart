import 'package:flutter/material.dart';

import 'empty_state.dart';

/// Экран ошибки загрузки с кнопкой «Повторить».
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.wifi_off_rounded,
      title: 'Не удалось загрузить',
      subtitle: message,
      actionLabel: 'Повторить',
      actionIcon: Icons.refresh,
      onAction: onRetry,
      isError: true,
    );
  }
}
