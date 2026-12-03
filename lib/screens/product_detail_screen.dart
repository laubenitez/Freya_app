// lib/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/product_hover_card.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductItem product;
  final void Function(int quantity) onAddToCart;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const crimson = Color(0xFF9E1B24);
  static const ink = Color(0xFF1A1817);
  static const bg = Color(0xFFFFF8F5);

  int _qty = 1;
  int _shade = 0;
  bool _fav = false;

  ProductItem get p => widget.product;

  void _add() {
    Navigator.of(context).pop();
    widget.onAddToCart(_qty);
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap, Color? color}) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 21, color: color ?? ink),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, top + 8, 16, 0),
      child: Container(
        height: 360,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.accentTint, const Color(0xFFFBD9DC)],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              // Halo suave detrás del producto
              Positioned(
                right: -60,
                top: -40,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.7),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(40, 56, 40, 40),
                  child: Hero(
                    tag: 'product-${p.id}',
                    child: Image.asset(
                      p.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.spa, color: crimson, size: 64),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: _circleButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Positioned(
                right: 14,
                top: 14,
                child: _circleButton(
                  icon: _fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: crimson,
                  onTap: () => setState(() => _fav = !_fav),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shadeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Tono',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink),
            ),
            const SizedBox(width: 8),
            Text(
              p.shades[_shade].name,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6F6560),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(p.shades.length, (i) {
            final selected = i == _shade;
            final shade = p.shades[i];
            return GestureDetector(
              onTap: () => setState(() => _shade = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? crimson : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: shade.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x14000000)),
                  ),
                  child: selected
                      ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                      : null,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _chip(String text, {Color? bgColor, Color? fg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor ?? const Color(0xFFFCEEEF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg ?? crimson,
        ),
      ),
    );
  }

  Widget _bottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFCEEEF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                    icon: const Icon(Icons.remove_rounded, size: 20),
                    color: crimson,
                  ),
                  SizedBox(
                    width: 22,
                    child: Text(
                      '$_qty',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _qty++),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    color: crimson,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _add,
                style: FilledButton.styleFrom(
                  backgroundColor: crimson,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: Text(
                  'Agregar · ${ProductItem.formatCop(p.priceValue * _qty)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = p.rating >= 4.9;

    return Scaffold(
      backgroundColor: bg,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: GoogleFonts.grandHotel(
                                  fontSize: 34,
                                  color: ink,
                                  height: 1.05,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                p.formattedPrice,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: crimson,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 18, color: Color(0xFFE0A21B)),
                            const SizedBox(width: 4),
                            Text(
                              p.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(width: 12),
                            _chip(p.category.toUpperCase()),
                            if (isFavorite) ...[
                              const SizedBox(width: 8),
                              _chip(
                                'FAVORITO FREYA',
                                bgColor: crimson,
                                fg: Colors.white,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          p.description ?? p.subtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: Color(0xFF5D534E),
                          ),
                        ),
                        if (p.shades.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          _shadeSelector(),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }
}