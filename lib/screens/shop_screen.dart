// lib/screens/shop_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/product_hover_card.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const _categories = ['Todo', 'Rostro', 'Ojos', 'Labios', 'Cuidado'];
  String _selectedCategory = 'Todo';
  String _search = '';
  bool _cartExpanded = false;
  final Map<String, int> _quantities = {};

  static const _products = [
    ProductItem(
      id: 'base',
      category: 'Rostro',
      name: 'Base Fluida Segunda Piel',
      subtitle: 'Cobertura modulable con acabado satinado natural.',
      priceValue: 150000,
      rating: 4.8,
      imagePath: 'assets/images/base.png',
      accentTint: Color(0xFFFFF4EE),
    ),
    ProductItem(
      id: 'corrector',
      category: 'Rostro',
      name: 'Corrector Líquido Luminoso',
      subtitle: 'Ilumina la mirada y difumina imperfecciones.',
      priceValue: 110000,
      rating: 4.8,
      imagePath: 'assets/images/corrector.png',
      accentTint: Color(0xFFFFF2F4),
    ),
    ProductItem(
      id: 'polvo',
      category: 'Rostro',
      name: 'Polvo Traslúcido Seda',
      subtitle: 'Polvo suelto ultrafino que sella sin resecar.',
      priceValue: 125000,
      rating: 4.9,
      imagePath: 'assets/images/polvo.png',
      accentTint: Color(0xFFFAF3EE),
    ),
    ProductItem(
      id: 'rubor',
      category: 'Rostro',
      name: 'Rubor Crema Terciopelo',
      subtitle: 'Rubor fundente de acabado suave y modulable.',
      priceValue: 105000,
      rating: 4.7,
      imagePath: 'assets/images/rubor.png',
      accentTint: Color(0xFFFFECEE),
    ),
    ProductItem(
      id: 'gloss',
      category: 'Labios',
      name: 'Gloss Espejo Rubí',
      subtitle: 'Brillo labial confortable con efecto jugoso.',
      priceValue: 95000,
      rating: 4.8,
      imagePath: 'assets/images/gloss.png',
      accentTint: Color(0xFFFFEEF1),
    ),
    ProductItem(
      id: 'labial',
      category: 'Labios',
      name: 'Labial Satinado Reina',
      subtitle: 'Color intenso y cremoso de larga duración.',
      priceValue: 115000,
      rating: 4.9,
      imagePath: 'assets/images/labial.png',
      accentTint: Color(0xFFFCE9EC),
    ),
    ProductItem(
      id: 'paleta',
      category: 'Ojos',
      name: 'Paleta Editorial Freya',
      subtitle: 'Tonos neutros cálidos y destellos metálicos.',
      priceValue: 185000,
      rating: 4.9,
      imagePath: 'assets/images/paleta.png',
      accentTint: Color(0xFFFFF5EC),
    ),
    ProductItem(
      id: 'serum',
      category: 'Cuidado',
      name: 'Sérum Preparador Botánico',
      subtitle: 'Hidratación previa al maquillaje para mayor fijación.',
      priceValue: 140000,
      rating: 4.8,
      imagePath: 'assets/images/serum.png',
      accentTint: Color(0xFFF3F8F4),
    ),
  ];

  int get _totalItems =>
      _quantities.values.fold(0, (sum, qty) => sum + qty);

  int get _subtotal {
    int total = 0;
    for (final entry in _quantities.entries) {
      final prod = _products.firstWhere((p) => p.id == entry.key);
      total += prod.priceValue * entry.value;
    }
    return total;
  }

  String _formatCop(int value) {
    final digits = value.toString();
    final buf = StringBuffer('\$');
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  void _addToCart(ProductItem item) {
    setState(() {
      _quantities[item.id] = (_quantities[item.id] ?? 0) + 1;
      _cartExpanded = true;
    });
  }

  void _changeQty(String id, int delta) {
    setState(() {
      final next = (_quantities[id] ?? 0) + delta;
      if (next <= 0) {
        _quantities.remove(id);
      } else {
        _quantities[id] = next;
      }
      if (_quantities.isEmpty) _cartExpanded = false;
    });
  }

  List<ProductItem> get _filtered {
    return _products.where((p) {
      final catOk = _selectedCategory == 'Todo' || p.category == _selectedCategory;
      final q = _search.trim().toLowerCase();
      final searchOk = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.subtitle.toLowerCase().contains(q);
      return catOk && searchOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);
    final items = _filtered;
    final cartEntries = _quantities.entries.toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Compras Freya',
                  style: GoogleFonts.grandHotel(
                    fontSize: 38,
                    color: const Color(0xFF1A1817),
                    height: 1.0,
                  ),
                ),
                const Spacer(),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => setState(() => _cartExpanded = !_cartExpanded),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _cartExpanded ? crimson : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: crimson.withValues(alpha: 0.35),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D000000),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_rounded,
                            size: 18,
                            color: _cartExpanded ? Colors.white : crimson,
                          ),
                          const SizedBox(width: 6),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: Text(
                              '$_totalItems',
                              key: ValueKey(_totalItems),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _cartExpanded
                                    ? Colors.white
                                    : const Color(0xFF1A1817),
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            _cartExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: _cartExpanded ? Colors.white : crimson,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Carrito desplegable animado
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: !_cartExpanded
                  ? const SizedBox.shrink()
                  : Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 4),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: crimson.withValues(alpha: 0.3),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x149E1B24),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: cartEntries.isEmpty
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Tu carrito está vacío por ahora.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF6F6560),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _cartExpanded = false),
                                  child: const Text(
                                    'Cerrar',
                                    style: TextStyle(color: crimson),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.shopping_bag_outlined,
                                      size: 16,
                                      color: crimson,
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'Tu Carrito',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const Spacer(),
                                    InkWell(
                                      onTap: () =>
                                          setState(() => _cartExpanded = false),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: Color(0xFF6F6560),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 14),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxHeight: 132,
                                  ),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: cartEntries.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, idx) {
                                      final entry = cartEntries[idx];
                                      final prod = _products.firstWhere(
                                        (p) => p.id == entry.key,
                                      );
                                      return Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Image.asset(
                                              prod.imagePath,
                                              width: 36,
                                              height: 36,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  Container(
                                                width: 36,
                                                height: 36,
                                                color: const Color(0xFFFCEEEF),
                                                child: const Icon(
                                                  Icons.spa,
                                                  size: 16,
                                                  color: crimson,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  prod.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  prod.formattedPrice,
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    color: crimson,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            onPressed: () =>
                                                _changeQty(prod.id, -1),
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                              size: 18,
                                            ),
                                          ),
                                          Text(
                                            '${entry.value}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            onPressed: () =>
                                                _changeQty(prod.id, 1),
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                              size: 18,
                                              color: crimson,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                const Divider(height: 14),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Subtotal',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      _formatCop(_subtotal),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        color: crimson,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),
            ),

            const SizedBox(height: 10),
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Buscar bases, labiales, paletas...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFEDE4DC)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: crimson, width: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: crimson,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF4A423E),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: selected ? crimson : const Color(0xFFEDE4DC),
                      ),
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.66,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ProductHoverCard(
                    product: item,
                    onAddToCart: () => _addToCart(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}