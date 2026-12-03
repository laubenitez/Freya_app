// lib/widgets/freya_nav_bar.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FreyaNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const FreyaNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Barra de navegación flotante tipo píldora, con indicador deslizante.
class FreyaNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FreyaNavItem> items;

  static const defaultItems = [
    FreyaNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Inicio',
    ),
    FreyaNavItem(
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
      label: 'Compras',
    ),
    FreyaNavItem(
      icon: Icons.style_outlined,
      activeIcon: Icons.style_rounded,
      label: 'Solitario',
    ),
  ];

  const FreyaNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = defaultItems,
  });

  static const double _height = 68;
  static const double _pad = 6;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
        child: Container(
          height: _height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_height / 2),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFAE212B), Color(0xFF86131B)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF9E1B24).withValues(alpha: 0.38),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              const BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(_pad),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemW = constraints.maxWidth / items.length;
                final h = constraints.maxHeight;

                return Stack(
                  children: [
                    // Indicador deslizante
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutBack,
                      left: itemW * currentIndex,
                      top: 0,
                      width: itemW,
                      height: h,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(h / 2 - 2),
                          color: Colors.black.withValues(alpha: 0.2),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(items.length, (i) {
                        final selected = i == currentIndex;
                        final item = items[i];
                        final color = Colors.white
                            .withValues(alpha: selected ? 1.0 : 0.72);

                        return SizedBox(
                          width: itemW,
                          height: h,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (i != currentIndex) {
                                HapticFeedback.selectionClick();
                              }
                              onTap(i);
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedScale(
                                  scale: selected ? 1.12 : 1.0,
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutBack,
                                  child: Icon(
                                    selected ? item.activeIcon : item.icon,
                                    size: 24,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 220),
                                  style: TextStyle(
                                    fontSize: 11,
                                    height: 1.1,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: color,
                                  ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutBack,
                                  width: selected ? 5 : 0,
                                  height: selected ? 5 : 0,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}