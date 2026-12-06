/// Рейтинг товара: средняя оценка и количество отзывов.
class Rating {
  final double rate;
  final int count;

  const Rating({required this.rate, required this.count});
}

/// Товар магазина. Поля соответствуют ответу https://dummyjson.com/products
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;

  /// Маленькая картинка для карточки в каталоге (`thumbnail` в API).
  final String image;

  /// Все фотографии товара — для карусели на экране товара.
  final List<String> images;
  final Rating rating;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    this.images = const [],
  });

  /// Фото для карусели. Если у товара нет списка фото — показываем превью.
  List<String> get gallery => images.isNotEmpty ? images : [image];

  factory Product.fromJson(Map<String, dynamic> json) {
    final images = json['images'];
    final reviews = json['reviews'];

    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      // Цена приходит то как 109 (int), то как 22.3 (double).
      // Прямое `as double` упадёт на int, поэтому приводим через num.
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      // `image` — ключ из старого кэша (до перехода на DummyJSON).
      image: json['thumbnail'] as String? ?? json['image'] as String? ?? '',
      images: images is List ? images.whereType<String>().toList() : const [],
      rating: Rating(
        rate: _parseRate(json['rating']),
        // API отдаёт список отзывов, нам нужно только их количество.
        // В кэше на диске храним готовое число `reviewCount`.
        count: reviews is List
            ? reviews.length
            : (json['reviewCount'] as num? ?? 0).toInt(),
      ),
    );
  }

  /// В DummyJSON рейтинг — просто число (4 или 4.5).
  /// В старом кэше он был объектом {rate, count} — тоже читаем, чтобы
  /// сохранённая корзина не потерялась после обновления приложения.
  static double _parseRate(Object? value) => switch (value) {
    num rate => rate.toDouble(),
    {'rate': num rate} => rate.toDouble(),
    _ => 0,
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'description': description,
    'category': category,
    'thumbnail': image,
    'images': images,
    'rating': rating.rate,
    'reviewCount': rating.count,
  };

  // Два товара считаются одинаковыми, если у них один id.
  // Это нужно, чтобы корзина находила уже добавленный товар.
  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
