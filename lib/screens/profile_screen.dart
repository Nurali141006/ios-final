import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/cart_promotion.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';

/// Профиль: аккаунт, статистика, выбор темы, акции.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: const [
          _AccountCard(),
          SizedBox(height: 12),
          _StatsRow(),
          _SectionTitle('Оформление'),
          _ThemeCard(),
          _SectionTitle('Акции'),
          _PromoInfoCard(),
          _SectionTitle('О приложении'),
          Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Clothing Store'),
              subtitle: Text('Учебный проект · данные из DummyJSON'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Аватар, имя и кнопка входа / выхода.
class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final username = auth.username;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              child: username == null
                  ? const Icon(Icons.person, size: 32)
                  : Text(
                      username[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username ?? 'Гость',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    username == null
                        ? 'Войдите, чтобы оформлять заказы'
                        : 'Вы вошли в аккаунт',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (username == null)
                    FilledButton.icon(
                      onPressed: () => context.push('/login'),
                      icon: const Icon(Icons.login),
                      label: const Text('Войти'),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: () => context.read<AuthProvider>().logout(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Выйти'),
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

/// Две плитки: сколько в избранном и в корзине. Нажатие открывает вкладку.
class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    final favorites = context.select<FavoritesProvider, int>((f) => f.count);
    final inCart = context.select<CartProvider, int>((c) => c.totalCount);

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.favorite,
            iconColor: Colors.redAccent,
            value: '$favorites',
            label: 'В избранном',
            onTap: () => context.go('/favorites'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            icon: Icons.shopping_bag,
            iconColor: Theme.of(context).colorScheme.primary,
            value: '$inCart',
            label: 'В корзине',
            onTap: () => context.go('/cart'),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final VoidCallback onTap;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(height: 8),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Выбор темы: светлая / как в системе / тёмная.
class _ThemeCard extends StatelessWidget {
  const _ThemeCard();

  static const _options = [
    (ThemeMode.light, Icons.light_mode_outlined, 'Светлая'),
    (ThemeMode.system, Icons.brightness_auto_outlined, 'Как в системе'),
    (ThemeMode.dark, Icons.dark_mode_outlined, 'Тёмная'),
  ];

  @override
  Widget build(BuildContext context) {
    final current = context.select<ThemeProvider, ThemeMode>(
      (theme) => theme.themeMode,
    );
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (mode, icon, label) in _options)
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              trailing: mode == current
                  ? Icon(Icons.check_circle, color: primary)
                  : null,
              onTap: () => context.read<ThemeProvider>().setThemeMode(mode),
            ),
        ],
      ),
    );
  }
}

class _PromoInfoCard extends StatelessWidget {
  const _PromoInfoCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const n = CartPromotion.unitsPerFreeItem;

    return Card(
      color: scheme.tertiaryContainer,
      child: ListTile(
        leading: Icon(Icons.redeem, color: scheme.onTertiaryContainer),
        title: Text(
          'Купи $n — плати за ${n - 1}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: scheme.onTertiaryContainer,
          ),
        ),
        subtitle: Text(
          'На каждые $n товаров в корзине самый дешёвый — бесплатно',
          style: TextStyle(color: scheme.onTertiaryContainer),
        ),
      ),
    );
  }
}
