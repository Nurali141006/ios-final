String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

String categoryLabel(String category) => switch (category) {
  'mens-shirts' => 'Рубашки',
  'tops' => 'Топы',
  'womens-dresses' => 'Платья',
  'mens-shoes' => 'Мужская обувь',
  'womens-shoes' => 'Женская обувь',
  'womens-bags' => 'Сумки',
  _ => category,
};

String plural(int n, String one, String few, String many) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
  return many;
}

String itemsCount(int n) => '$n ${plural(n, 'товар', 'товара', 'товаров')}';
