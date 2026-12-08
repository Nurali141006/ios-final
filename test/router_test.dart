import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('deep link /product/1 opens product', (tester) async {
    await pumpTestApp(tester, '/product/1');
    expect(find.textContaining('Test Jacket'), findsOneWidget);
    expect(find.text('В корзину'), findsOneWidget);
  });

  testWidgets('product photos are shown in a PageView carousel', (
    tester,
  ) async {
    await pumpTestApp(tester, '/product/1');
    expect(find.byType(PageView), findsOneWidget);
  });

  testWidgets('non-clothing id shows "not found"', (tester) async {
    await pumpTestApp(tester, '/product/5');
    expect(find.text('Товар не найден'), findsOneWidget);
  });

  testWidgets('broken id does not crash', (tester) async {
    await pumpTestApp(tester, '/product/abc');
    expect(find.text('Товар не найден'), findsOneWidget);
  });

  testWidgets('unknown route shows error page', (tester) async {
    await pumpTestApp(tester, '/something/else');
    expect(find.text('Страница не найдена'), findsOneWidget);
  });

  testWidgets('quick add on catalog card shows up in cart tab', (tester) async {
    await pumpTestApp(tester, '/');
    expect(find.text('Купи 5 — плати за 4'), findsOneWidget);

    // Тестовый экран 800×600 — сначала прокручиваем к кнопке.
    final addButton = find.byIcon(Icons.add_shopping_cart).first;
    await tester.ensureVisible(addButton);
    await tester.pump();
    await tester.tap(addButton);
    await tester.pump();

    // Переходим на вкладку «Корзина» в нижней навигации.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Корзина'),
      ),
    );
    await settle(tester);

    expect(find.text('До подарка ещё 4 товара'), findsOneWidget);
  });
}
