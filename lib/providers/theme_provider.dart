import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Текущая тема приложения: светлая, тёмная или как в системе.
class ThemeProvider extends ChangeNotifier {
  final StorageService? _storage;
  ThemeMode _themeMode;

  /// [initialMode] читается с диска в main() ещё до runApp(),
  /// поэтому приложение сразу стартует в нужной теме, без мигания.
  ThemeProvider({this._storage, ThemeMode initialMode = ThemeMode.system})
    : _themeMode = initialMode;

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    _storage?.saveThemeMode(mode);
  }
}
