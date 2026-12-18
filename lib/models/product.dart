class Rating {
  final double rate;
  final int count;

  const Rating({required this.rate, required this.count});
}

class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;

  final String image;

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

  List<String> get gallery => images.isNotEmpty ? images : [image];

  factory Product.fromJson(Map<String, dynamic> json) {
    final images = json['images'];
    final reviews = json['reviews'];

    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      image: json['thumbnail'] as String? ?? json['image'] as String? ?? '',
      images: images is List ? images.whereType<String>().toList() : const [],
      rating: Rating(
        rate: _parseRate(json['rating']),
        count: reviews is List
            ? reviews.length
            : (json['reviewCount'] as num? ?? 0).toInt(),
      ),
    );
  }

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

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
