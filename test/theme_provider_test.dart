import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_project/providers/theme_provider.dart';
import 'package:final_project/services/storage_service.dart';

void main() {
  test('first launch uses system theme', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();

    expect(storage.loadThemeMode(), ThemeMode.system);
  });

  test('setThemeMode changes theme and notifies', () {
    final theme = ThemeProvider();
    var notified = 0;
    theme.addListener(() => notified++);

    theme.setThemeMode(ThemeMode.dark);
    theme.setThemeMode(ThemeMode.dark); // то же значение — без уведомления

    expect(theme.themeMode, ThemeMode.dark);
    expect(notified, 1);
  });

  test('chosen theme survives restart', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();

    ThemeProvider(storage: storage).setThemeMode(ThemeMode.dark);

    // «Перезапуск»: читаем тему с диска, как в main().
    expect(storage.loadThemeMode(), ThemeMode.dark);
  });
}
