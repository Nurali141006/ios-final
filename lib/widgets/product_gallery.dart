import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_image.dart';

/// Карусель фотографий товара: листается пальцем (PageView),
/// снизу точки — какое фото сейчас открыто.
///
/// Первое фото обёрнуто в Hero, поэтому картинка из карточки каталога
/// «перелетает» именно на него.
class ProductGallery extends StatefulWidget {
  final Product product;

  const ProductGallery({super.key, required this.product});

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.product.gallery;

    return Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: photos.length,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) => ProductImage(
            product: widget.product,
            imageUrl: photos[index],
            hero: index == 0,
            padding: const EdgeInsets.all(28),
          ),
        ),
        // Точки показываем, только если фото больше одного.
        if (photos.length > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: _PageDots(count: photos.length, current: _page),
          ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  final int count;
  final int current;

  const _PageDots({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            // Активная точка — вытянутая «таблетка».
            width: i == current ? 18 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == current ? color : color.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
