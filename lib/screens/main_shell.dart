import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';

/// Каркас с нижней навигацией: Каталог / Избранное / Корзина / Профиль.
///
/// [navigationShell] от GoRouter (StatefulShellRoute) хранит отдельный стек
/// экранов для каждой вкладки: если открыть товар в каталоге, перейти
/// в корзину и вернуться — товар останется открытым.
class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      // Повторное нажатие на текущую вкладку возвращает к её началу.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // select: значки перерисуются, только когда изменятся эти числа.
    final cartCount = context.select<CartProvider, int>(
      (cart) => cart.totalCount,
    );
    final favoritesCount = context.select<FavoritesProvider, int>(
      (favorites) => favorites.count,
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTabSelected,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Каталог',
          ),
          NavigationDestination(
            icon: _CountBadge(
              count: favoritesCount,
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: _CountBadge(
              count: favoritesCount,
              child: const Icon(Icons.favorite),
            ),
            label: 'Избранное',
          ),
          NavigationDestination(
            icon: _CountBadge(
              count: cartCount,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: _CountBadge(
              count: cartCount,
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Корзина',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  final Widget child;

  const _CountBadge({required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: child,
    );
  }
}
