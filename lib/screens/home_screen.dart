import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);
    const ink = Color(0xFF1A1817);

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Top bar con logo PNG sin fondo
                Row(
                  children: [
                    Image.asset(
                      'assets/images/freya_queen_logo.png',
                      width: 36,
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Freya',
                      style: GoogleFonts.grandHotel(
                        fontSize: 36,
                        color: crimson,
                        height: 1.0,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEEEF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: crimson.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Text(
                        'COLECCIÓN 2026',
                        style: TextStyle(
                          color: crimson,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Hero colorido sobre Freya
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF4F1),
                        Color(0xFFFCE6E8),
                        Color(0xFFF8EFEA),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFEBD4CE)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x149E1B24),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'UNIVERSO FREYA · BELLEZA & JUEGO',
                        style: TextStyle(
                          color: crimson,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Maquillaje Editorial y Solitario',
                        style: GoogleFonts.grandHotel(
                          fontSize: 40,
                          color: ink,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Freya combina fórmulas ligeras de acabado luminoso con una '
                        'estética clásica y cálida. Descubre todos los productos en la '
                        'tienda o relájate con una partida de Solitario Freya.',
                        style: TextStyle(
                          color: Color(0xFF4F4642),
                          fontSize: 14,
                          height: 1.48,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _HoverPillButton(
                            label: 'Ver Compras',
                            icon: Icons.shopping_bag_rounded,
                            primary: true,
                            onTap: () => onNavigateTab(1),
                          ),
                          _HoverPillButton(
                            label: 'Jugar Solitario',
                            icon: Icons.style_rounded,
                            primary: false,
                            onTap: () => onNavigateTab(2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Franja de datos destacados de la marca
                Row(
                  children: const [
                    Expanded(
                      child: _MetricCard(
                        value: '100%',
                        label: 'Acabado piel real',
                        accent: Color(0xFF9E1B24),
                        bg: Color(0xFFFFF5F5),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        value: '8+',
                        label: 'Esenciales Freya',
                        accent: Color(0xFFB55A22),
                        bg: Color(0xFFFFF8F2),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        value: 'Queen',
                        label: 'Edición Solitario',
                        accent: Color(0xFF7D1935),
                        bg: Color(0xFFFDF3F7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                Text(
                  'Esencia de la Marca',
                  style: GoogleFonts.grandHotel(
                    fontSize: 34,
                    color: ink,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 12),

                const _FeatureHoverCard(
                  badge: 'ROSTRO & PIEL',
                  title: 'Texturas que respiran contigo',
                  description:
                      'Bases fluidas, correctores luminosos y polvos traslúcidos pensados '
                      'para unificar el tono sin saturar ni marcar líneas.',
                  accentColor: Color(0xFF9E1B24),
                  tintBg: Color(0xFFFFF6F6),
                  icon: Icons.face_retouching_natural,
                ),
                const SizedBox(height: 12),
                const _FeatureHoverCard(
                  badge: 'LABIOS & MIRADA',
                  title: 'Pigmentos vibrantes y brillo espejo',
                  description:
                      'Desde gloss rubí y labiales satinados hasta paletas cálidas para '
                      'elevar cualquier look en segundos.',
                  accentColor: Color(0xFFC45B28),
                  tintBg: Color(0xFFFFF8F3),
                  icon: Icons.auto_awesome,
                ),
                const SizedBox(height: 12),
                const _FeatureHoverCard(
                badge: 'SOLITARIO FREYA',
                title: 'Cartas con el sello de la Reina',
                description:
                    'Disfruta del juego clásico con reversos ilustrados con el logo '
                    'de Freya, cronómetro y botón para devolver cada jugada.',
                accentColor: Color(0xFF8A1C3A),
                tintBg: Color(0xFFFDF4F8),
                icon: Icons.workspace_premium_outlined,
              ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatefulWidget {
  final String value;
  final String label;
  final Color accent;
  final Color bg;

  const _MetricCard({
    required this.value,
    required this.label,
    required this.accent,
    required this.bg,
  });

  @override
  State<_MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<_MetricCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: widget.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered
                ? widget.accent.withValues(alpha: 0.5)
                : const Color(0xFFEDE2DC),
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: widget.accent.withValues(alpha: 0.14),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Column(
          children: [
            Text(
              widget.value,
              style: TextStyle(
                color: widget.accent,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF5D534E),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureHoverCard extends StatefulWidget {
  final String badge;
  final String title;
  final String description;
  final Color accentColor;
  final Color tintBg;
  final IconData icon;

  const _FeatureHoverCard({
    required this.badge,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.tintBg,
    required this.icon,
  });

  @override
  State<_FeatureHoverCard> createState() => _FeatureHoverCardState();
}

class _FeatureHoverCardState extends State<_FeatureHoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hovered
                ? widget.accentColor.withValues(alpha: 0.55)
                : const Color(0xFFEDE4DC),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? widget.accentColor.withValues(alpha: 0.16)
                  : const Color(0x09000000),
              blurRadius: _hovered ? 18 : 8,
              offset: Offset(0, _hovered ? 8 : 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _hovered ? widget.accentColor : widget.tintBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                widget.icon,
                color: _hovered ? Colors.white : widget.accentColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.badge,
                    style: TextStyle(
                      color: widget.accentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Color(0xFF1A1817),
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.description,
                    style: const TextStyle(
                      color: Color(0xFF6F6560),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverPillButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  const _HoverPillButton({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  @override
  State<_HoverPillButton> createState() => _HoverPillButtonState();
}

class _HoverPillButtonState extends State<_HoverPillButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);
    final bg = widget.primary
        ? (_hovered ? const Color(0xFF7B1219) : crimson)
        : (_hovered ? const Color(0xFFFCE6E8) : Colors.white);
    final fg = widget.primary ? Colors.white : crimson;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: crimson.withValues(alpha: 0.4)),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: crimson.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 17, color: fg),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}