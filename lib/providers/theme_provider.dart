import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService? _storage;
  ThemeMode _themeMode;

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
