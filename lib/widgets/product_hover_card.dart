// lib/widgets/product_hover_card.dart
import 'package:flutter/material.dart';

class ProductShade {
  final String name;
  final Color color;

  const ProductShade({required this.name, required this.color});
}

class ProductItem {
  final String id;
  final String category;
  final String name;
  final String subtitle;
  final int priceValue;
  final double rating;
  final String imagePath;
  final Color accentTint;
  final String? description;
  final List<ProductShade> shades;

  const ProductItem({
    required this.id,
    required this.category,
    required this.name,
    required this.subtitle,
    required this.priceValue,
    required this.rating,
    required this.imagePath,
    required this.accentTint,
    this.description,
    this.shades = const [],
  });

  static String formatCop(int value) {
    final digits = value.toString();
    final buf = StringBuffer('\$');
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  String get formattedPrice => formatCop(priceValue);
}

class ProductHoverCard extends StatefulWidget {
  final ProductItem product;
  final VoidCallback onAddToCart;
  final VoidCallback? onTap;

  const ProductHoverCard({
    super.key,
    required this.product,
    required this.onAddToCart,
    this.onTap,
  });

  @override
  State<ProductHoverCard> createState() => _ProductHoverCardState();
}

class _ProductHoverCardState extends State<ProductHoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);
    final p = widget.product;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? crimson.withValues(alpha: 0.45)
                  : const Color(0xFFEDE4DC),
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? crimson.withValues(alpha: 0.14)
                    : const Color(0x0A000000),
                blurRadius: _hovered ? 16 : 8,
                offset: Offset(0, _hovered ? 8 : 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: p.accentTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Hero(
                        tag: 'product-${p.id}',
                        child: Image.asset(
                          p.imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(Icons.spa, color: crimson, size: 32),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: Color(0xFFE0A21B)),
                        const SizedBox(width: 3),
                        Text(
                          p.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6F6560),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1817),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.formattedPrice,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: crimson,
                            ),
                          ),
                        ),
                        Material(
                          color: crimson,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: widget.onAddToCart,
                            child: const Padding(
                              padding: EdgeInsets.all(7),
                              child: Icon(Icons.add_rounded,
                                  size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}