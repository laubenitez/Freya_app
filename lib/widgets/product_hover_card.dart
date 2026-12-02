// lib/widgets/product_hover_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductItem {
  final String id;
  final String category;
  final String name;
  final String subtitle;
  final int priceValue;
  final double rating;
  final String imagePath;
  final Color accentTint;

  const ProductItem({
    required this.id,
    required this.category,
    required this.name,
    required this.subtitle,
    required this.priceValue,
    required this.rating,
    required this.imagePath,
    this.accentTint = const Color(0xFFFDF2EE),
  });

  String get formattedPrice {
    final digits = priceValue.toString();
    final buffer = StringBuffer('\$');
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

class ProductHoverCard extends StatefulWidget {
  final ProductItem product;
  final VoidCallback onAddToCart;

  const ProductHoverCard({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductHoverCard> createState() => _ProductHoverCardState();
}

class _ProductHoverCardState extends State<ProductHoverCard> {
  bool _hovered = false;
  bool _favorite = false;
  bool _justAdded = false;

  void _handleAdd() {
    widget.onAddToCart();
    setState(() => _justAdded = true);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _justAdded = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _hovered = true),
        onTapUp: (_) => setState(() => _hovered = false),
        onTapCancel: () => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? crimson.withValues(alpha: 0.5)
                  : const Color(0xFFEDE4DC),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? crimson.withValues(alpha: 0.18)
                    : const Color(0x0B000000),
                blurRadius: _hovered ? 22 : 10,
                offset: Offset(0, _hovered ? 10 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(19),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        width: double.infinity,
                        color: _hovered
                            ? const Color(0xFFFCE8E9)
                            : widget.product.accentTint,
                        child: AnimatedScale(
                          scale: _hovered ? 1.08 : 1.0,
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          child: Image.asset(
                            widget.product.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.spa_outlined,
                                    color: crimson,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.product.category,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: crimson,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.product.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6F6560),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: InkWell(
                        onTap: () => setState(() => _favorite = !_favorite),
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedScale(
                          scale: _favorite ? 1.12 : 1.0,
                          duration: const Duration(milliseconds: 180),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.white.withValues(alpha: 0.94),
                            child: Icon(
                              _favorite ? Icons.favorite : Icons.favorite_border,
                              size: 15,
                              color: _favorite
                                  ? crimson
                                  : const Color(0xFF555555),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.grandHotel(
                              fontSize: 22,
                              height: 1.05,
                              color: const Color(0xFF1A1817),
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFD49B35),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          widget.product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.product.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF6F6560),
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.product.formattedPrice,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1817),
                          ),
                        ),
                        InkWell(
                          onTap: _handleAdd,
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _justAdded
                                  ? const Color(0xFF2E6F40)
                                  : (_hovered
                                      ? crimson
                                      : const Color(0xFFFCEEEF)),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Text(
                                _justAdded ? '✓ Listo' : '+ Añadir',
                                key: ValueKey(_justAdded),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: (_justAdded || _hovered)
                                      ? Colors.white
                                      : crimson,
                                ),
                              ),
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