/// Цена в долларах: 12.5 → "$12.50".
String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

/// Название категории из API → подпись для пользователя.
String categoryLabel(String category) => switch (category) {
  'mens-shirts' => 'Рубашки',
  'tops' => 'Топы',
  'womens-dresses' => 'Платья',
  'mens-shoes' => 'Мужская обувь',
  'womens-shoes' => 'Женская обувь',
  'womens-bags' => 'Сумки',
  _ => category,
};

/// Русское склонение по числу: plural(1, 'товар', 'товара', 'товаров').
/// 1 товар, 2 товара, 5 товаров, 11 товаров, 21 товар.
String plural(int n, String one, String few, String many) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
  return many;
}

/// "1 товар", "3 товара", "5 товаров".
String itemsCount(int n) => '$n ${plural(n, 'товар', 'товара', 'товаров')}';
