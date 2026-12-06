import 'product.dart';

/// Позиция в корзине: товар и его количество.
class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, this.quantity = 1});

  /// Стоимость позиции с учётом количества.
  double get totalPrice => product.price * quantity;

  /// Возвращает копию с новым количеством (объект неизменяемый).
  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }

  // toJson / fromJson нужны, чтобы сохранять корзину на диск
  // и восстанавливать её после перезапуска приложения.
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num? ?? 1).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'quantity': quantity,
  };
}
