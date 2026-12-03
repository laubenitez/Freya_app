import 'dart:math' as math;

import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  static const crimson = Color(0xFF9E1B24);
  static const wine = Color(0xFF4A0E16);
  static const ink = Color(0xFF1A1817);
  static const cream = Color(0xFFFFF4F1);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _topBar(),
                const SizedBox(height: 18),
                _hero(),
                const SizedBox(height: 28),
                _story(),
                const SizedBox(height: 26),
                const Text(
                  '─ Tres musas, una marca ─',
                  style: TextStyle(
                    fontFamily: 'Grand Hotel',
                    fontSize: 34,
                    color: crimson,
                    height: 1.05,
                  ),
                ),
                const _PillarCard(
                  badge: 'LA DIOSA',
                  title: 'Freya, diosa de la belleza',
                  description:
                      'Nuestro nombre viene de la diosa nórdica del amor y la '
                      'belleza. Fórmulas luminosas que se sienten como piel.',
                  imagePath: 'assets/images/belleza.png',
                  fallbackIcon: Icons.auto_awesome_rounded,
                  accent: Color(0xFF9E1B24),
                  tint: Color(0xFFFFE9EA),
                  imageLeft: false,
                  tilt: 0.05,
                  isPhoto: false,
                ),
                const _PillarCard(
                  badge: 'EL PÓKER',
                  title: 'Actitud de mano ganadora',
                  description:
                      'Carmesí, negro y crema: la paleta de una mesa de póker. '
                      'Elegancia clásica con un toque atrevido.',
                  imagePath: 'assets/images/reina.jpg',
                  fallbackIcon: Icons.style_rounded,
                  accent: Color(0xFF1A1817),
                  tint: Color(0xFFF1E9E4),
                  imageLeft: true,
                  tilt: -0.1,
                  isPhoto: true,
                ),
                const _PillarCard(
                  badge: 'LA REINA',
                  title: 'Estrategia de chess queen',
                  description:
                      'La pieza más poderosa del tablero. Looks seguros, '
                      'pensados y con carácter.',
                  imagePath: 'assets/images/chess.png',
                  fallbackIcon: Icons.workspace_premium_rounded,
                  accent: Color(0xFF8A1C3A),
                  tint: Color(0xFFFBE6EE),
                  imageLeft: false,
                  tilt: -0.04,
                  isPhoto: false,
                ),
                const SizedBox(height: 34),
                const _CarouselHeader(),
                const SizedBox(height: 8),
                _ProductCarousel(onSeeCollection: () => onNavigateTab(1)),
                const SizedBox(height: 26),
                _closingBanner(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 8),
        Text(
          'Freya',
          style: TextStyle(
            fontFamily: 'Grand Hotel',
            fontSize: 36,
            color: crimson,
            height: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _hero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 470,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/freya_model.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF6D9D6), Color(0xFFE9A9AC), crimson],
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    size: 110,
                    color: Color(0x66FFFFFF),
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.35, 1.0],
                  colors: [Color(0x00000000), Color(0xEE3A0A11)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BELLEZA · PÓKER · CHESS QUEEN',
                    style: TextStyle(
                      color: Color(0xFFFFD9D6),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Belleza con\ncarácter de reina',
                    style: TextStyle(
                      fontFamily: 'Grand Hotel',
                      fontSize: 46,
                      color: cream,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Maquillaje inspirado en la diosa Freya, la elegancia del '
                    'póker y la estrategia de la reina del ajedrez.',
                    style: TextStyle(
                      color: Color(0xFFFBE9E6),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _PillButton(
                        label: 'Ver colección',
                        icon: Icons.shopping_bag_rounded,
                        primary: true,
                        onTap: () => onNavigateTab(1),
                      ),
                      _PillButton(
                        label: 'Jugar Solitario',
                        icon: Icons.style_rounded,
                        primary: false,
                        onTap: () => onNavigateTab(3),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _story() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF4F1), Color(0xFFFCE6E8), Color(0xFFF8EFEA)],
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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NUESTRA HISTORIA',
            style: TextStyle(
              color: crimson,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Nacida de una diosa',
            style: TextStyle(
              fontFamily: 'Grand Hotel',
              fontSize: 38,
              color: ink,
              height: 1.05,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Freya nace para mujeres que juegan con inteligencia y brillan '
            'con luz propia. Tomamos la belleza de la diosa, el glamour de '
            'una mesa de póker y la fuerza de una reina de ajedrez para crear '
            'maquillaje ligero, luminoso y lleno de personalidad.',
            style: TextStyle(color: Color(0xFF4F4642), fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _closingBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: wine,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Juega tus cartas',
            style: TextStyle(
              fontFamily: 'Grand Hotel',
              fontSize: 36,
              color: cream,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explora la colección o relájate con una partida de Solitario '
            'Freya, con cartas ilustradas con el sello de la reina.',
            style: TextStyle(
              color: Color(0xFFE8CFCB),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _PillButton(
                label: 'Ir a la tienda',
                icon: Icons.shopping_bag_rounded,
                primary: true,
                onTap: () => onNavigateTab(1),
              ),
              _PillButton(
                label: 'Solitario',
                icon: Icons.style_rounded,
                primary: false,
                onTap: () => onNavigateTab(3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScrollFx extends StatefulWidget {
  final Widget Function(BuildContext context, double progress, double parallax)
      builder;

  const _ScrollFx({required this.builder});

  @override
  State<_ScrollFx> createState() => _ScrollFxState();
}

class _ScrollFxState extends State<_ScrollFx> {
  ScrollPosition? _position;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next != _position) {
      _position?.removeListener(_onScroll);
      _position = next;
      _position?.addListener(_onScroll);
    }
  }

  void _onScroll() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double progress = 0;
    double parallax = 0;
    final ro = context.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize) {
      final viewH = MediaQuery.sizeOf(context).height;
      final top = ro.localToGlobal(Offset.zero).dy;
      final center = top + ro.size.height / 2;
      progress = ((viewH - top) / (viewH * 0.42)).clamp(0.0, 1.0);
      parallax = ((center - viewH / 2) / viewH).clamp(-1.0, 1.0);
    }
    return widget.builder(context, progress, parallax);
  }
}

class _PillarCard extends StatelessWidget {
  final String badge;
  final String title;
  final String description;
  final String imagePath;
  final IconData fallbackIcon;
  final Color accent;
  final Color tint;
  final bool imageLeft;
  final double tilt;
  final bool isPhoto;

  const _PillarCard({
    required this.badge,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.fallbackIcon,
    required this.accent,
    required this.tint,
    required this.imageLeft,
    required this.tilt,
    required this.isPhoto,
  });

  Widget _image() {
    final img = Image.asset(
      imagePath,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Center(
        child: Icon(
          fallbackIcon,
          size: 64,
          color: accent.withValues(alpha: 0.45),
        ),
      ),
    );
    if (!isPhoto) return img;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(10), child: img),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ScrollFx(
      builder: (context, progress, parallax) {
        final e = Curves.easeOutCubic.transform(progress);
        final dx = (imageLeft ? -48.0 : 48.0) * (1 - e);

        return Padding(
          padding: const EdgeInsets.only(top: 46),
          child: Opacity(
            opacity: e,
            child: Transform.translate(
              offset: Offset(0, 36 * (1 - e)),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 188),
                    padding: EdgeInsets.fromLTRB(
                      imageLeft ? 150 : 18,
                      20,
                      imageLeft ? 18 : 150,
                      20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFEDE4DC),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0F000000),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          badge,
                          style: TextStyle(
                            color: accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF1A1817),
                            fontSize: 16,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
                          style: const TextStyle(
                            color: Color(0xFF6F6560),
                            fontSize: 12.5,
                            height: 1.42,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 30,
                    left: imageLeft ? 14 : null,
                    right: imageLeft ? null : 14,
                    child: Transform.scale(
                      scale: 0.6 + 0.4 * e,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: tint,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -40,
                    left: imageLeft ? 10 : null,
                    right: imageLeft ? null : 10,
                    width: 132,
                    height: 214,
                    child: Transform.translate(
                      offset: Offset(dx, -parallax * 18),
                      child: Transform.rotate(
                        angle: tilt + parallax * 0.09,
                        child: Transform.scale(
                          scale: 0.7 + 0.3 * e,
                          child: _image(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CarouselHeader extends StatelessWidget {
  const _CarouselHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'LA BARAJA FREYA',
          style: TextStyle(
            color: HomeScreen.crimson,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.8,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Elige tu carta ganadora',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Grand Hotel',
            fontSize: 36,
            color: HomeScreen.ink,
            height: 1.05,
          ),
        ),
      ],
    );
  }
}

class _CardData {
  final String image;
  final String rank;
  final IconData suitIcon;
  final bool isDarkSuit;

  const _CardData(
    this.image,
    this.rank,
    this.suitIcon, {
    this.isDarkSuit = false,
  });
}

class _ProductCarousel extends StatefulWidget {
  final VoidCallback onSeeCollection;

  const _ProductCarousel({required this.onSeeCollection});

  @override
  State<_ProductCarousel> createState() => _ProductCarouselState();
}

class _ProductCarouselState extends State<_ProductCarousel> {
  static const _initial = 3;
  static const _cards = [
    _CardData('assets/images/gloss.png', 'J', Icons.favorite_rounded),
    _CardData('assets/images/rubor.png', '10', Icons.favorite_rounded),
    _CardData('assets/images/paleta.png', '9', Icons.favorite_rounded),
    _CardData('assets/images/serum.png', '8', Icons.favorite_rounded),
    _CardData('assets/images/labial.png', '7', Icons.favorite_rounded),
    _CardData('assets/images/base.png', 'Q', Icons.favorite_rounded),
    _CardData('assets/images/polvo.png', 'K', Icons.favorite_rounded),
    _CardData('assets/images/corrector.png', 'A', Icons.favorite_rounded),
  ];

  final PageController _ctrl = PageController(
    viewportFraction: 0.62,
    initialPage: _initial,
  );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double get _page {
    if (_ctrl.hasClients && _ctrl.position.haveDimensions) {
      return _ctrl.page ?? _initial.toDouble();
    }
    return _initial.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 400,
          child: PageView.builder(
            controller: _ctrl,
            clipBehavior: Clip.none,
            physics: const BouncingScrollPhysics(),
            itemCount: _cards.length,
            itemBuilder: (context, i) {
              return AnimatedBuilder(
                animation: _ctrl,
                builder: (context, _) {
                  final diff = i - _page;
                  final a = diff.abs().clamp(0.0, 1.0);
                  final focus = 1 - a;
                  final scale = 1 - 0.14 * a;
                  return Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..translate(0.0, a * 16)
                      ..rotateZ(diff.clamp(-2.0, 2.0) * 0.15)
                      ..scale(scale, scale, 1.0),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 20,
                      ),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 0.64,
                          child: _PlayingCard(
                            data: _cards[i],
                            focus: focus,
                            onTap: () {
                              if (focus > 0.7) {
                                widget.onSeeCollection();
                              } else {
                                _ctrl.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 380),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final current = _page.round();
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_cards.length, (i) {
                final active = i == current;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? HomeScreen.crimson : const Color(0xFFE4CFCB),
                    borderRadius: BorderRadius.circular(6),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}

class _PlayingCard extends StatelessWidget {
  final _CardData data;
  final double focus;
  final VoidCallback onTap;

  const _PlayingCard({
    required this.data,
    required this.focus,
    required this.onTap,
  });

  Widget _corner(Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          data.rank,
          style: TextStyle(
            color: color,
            fontSize: 20,
            height: 1.0,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Icon(data.suitIcon, color: color, size: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const crimson = HomeScreen.crimson;
    final suitColor = data.isDarkSuit
        ? HomeScreen.ink
        : const Color(0xFF5A1620);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6A0F18), Color(0xFF9E1B24), Color(0xFF5A0C14)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A0E16).withValues(alpha: 0.12 + 0.18 * focus),
              blurRadius: 14 + 12 * focus,
              offset: Offset(0, 8 + 8 * focus),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBF6F2),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEBDCD6)),
                    ),
                  ),
                ),
              ),
              Positioned(left: 13, top: 11, child: _corner(suitColor)),
              Positioned(
                right: 13,
                bottom: 11,
                child: Transform.rotate(angle: math.pi, child: _corner(suitColor)),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 40, 26, 84),
                  child: Image.asset(
                    data.image,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.spa_rounded,
                      color: crimson,
                      size: 40,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 40,
                child: IgnorePointer(
                  ignoring: focus < 0.7,
                  child: Opacity(
                    opacity: ((focus - 0.4) / 0.6).clamp(0.0, 1.0),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: crimson,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: crimson.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Text(
                          'VER COLECCIÓN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  const _PillButton({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  @override
  State<_PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<_PillButton> {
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
            border: Border.all(color: widget.primary ? bg : Colors.white),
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