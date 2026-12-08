import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/product_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../widgets/empty_state.dart';

/// Все маршруты приложения в одном месте.
///
///   ┌ нижняя навигация (StatefulShellRoute) ───────────────┐
///   │ /                     → каталог                      │
///   │ /product/:id          → товар (внутри вкладки)       │
///   │ /favorites            → избранное                    │
///   │ /favorites/product/:id→ товар (внутри вкладки)       │
///   │ /cart                 → корзина                      │
///   │ /profile              → профиль                      │
///   └──────────────────────────────────────────────────────┘
///   /login                  → вход (поверх нижней навигации)
///
/// Deep link `narxoz://store/product/83`: Android/iOS передают ссылку
/// во Flutter, GoRouter берёт из неё путь `/product/83` и открывает
/// товар во вкладке «Каталог». Под ним лежит каталог, поэтому кнопка
/// «Назад» работает. Схема `narxoz` и хост `store` заданы
/// в AndroidManifest.xml и Info.plist.
///
/// Экран товара вложен в вкладки (а не открыт поверх них), чтобы
/// Hero-анимация работала: Hero летает только внутри одного Navigator.
GoRouter createRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const CatalogScreen(),
                routes: [_productRoute()],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                builder: (context, state) => const FavoritesScreen(),
                routes: [_productRoute()],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // Вне нижней навигации: экран входа открывается поверх всего.
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    ],
    // Неизвестный адрес (например, narxoz://store/abc) — не падаем.
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Страница не найдена',
        actionLabel: 'В каталог',
        onAction: () => context.go('/'),
      ),
    ),
  );
}

/// Маршрут товара `product/:id` — вкладывается в каталог и в избранное.
GoRoute _productRoute() => GoRoute(
  path: 'product/:id',
  builder: (context, state) => ProductDetailScreen(
    // tryParse: при ссылке вида /product/abc получим null
    // и покажем «Товар не найден», а не упадём.
    productId: int.tryParse(state.pathParameters['id'] ?? ''),
  ),
);

/// Роутер приложения. Создаётся один раз.
final GoRouter appRouter = createRouter();
