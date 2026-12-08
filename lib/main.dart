import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/products_provider.dart';
import 'providers/theme_provider.dart';
import 'router/app_router.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Нужно перед любыми обращениями к плагинам до runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Читаем сохранённые данные с диска ДО запуска UI:
  // первый кадр уже в нужной теме, с корзиной и избранным.
  final storage = await StorageService.create();
  final themeMode = storage.loadThemeMode();

  // Токен — из зашифрованного хранилища (Keychain / Keystore).
  final secureStorage = SecureStorageService();
  final session = await secureStorage.readSession();

  runApp(
    ShopApp(
      storage: storage,
      initialThemeMode: themeMode,
      secureStorage: secureStorage,
      initialSession: session,
    ),
  );
}

class ShopApp extends StatelessWidget {
  final StorageService storage;
  final ThemeMode initialThemeMode;
  final SecureStorageService secureStorage;
  final AuthSession? initialSession;

  const ShopApp({
    super.key,
    required this.storage,
    required this.initialThemeMode,
    required this.secureStorage,
    this.initialSession,
  });

  @override
  Widget build(BuildContext context) {
    // Провайдеры создаются над MaterialApp, поэтому доступны на всех экранах.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              ThemeProvider(storage: storage, initialMode: initialThemeMode),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            secureStorage: secureStorage,
            initialSession: initialSession,
          ),
        ),
        // Сразу запускаем загрузку каталога при создании провайдера.
        ChangeNotifierProvider(
          create: (_) => ProductsProvider()..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CartProvider(storage: storage, initialItems: storage.loadCart()),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(
            storage: storage,
            initialItems: storage.loadFavorites(),
          ),
        ),
      ],
      child: const _ShopMaterialApp(),
    );
  }
}

/// Отдельный виджет, потому что context внутри ShopApp.build находится
/// ВЫШЕ MultiProvider и не видит ThemeProvider. Здесь context уже ниже.
class _ShopMaterialApp extends StatelessWidget {
  const _ShopMaterialApp();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp.router(
      routerConfig: appRouter,
      title: 'Clothing Store',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
    );
  }
}
