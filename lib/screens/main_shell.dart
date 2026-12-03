import 'package:flutter/material.dart';
import '../widgets/freya_nav_bar.dart';
import 'home_screen.dart';
import 'shop_screen.dart';
import 'solitaire_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _navItems = [
    FreyaNavItem(
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome,
      label: 'Freya',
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

  void _goToTab(int index) {
    if (index < 0 || index > 2) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onNavigateTab: _goToTab),
      const ShopScreen(),
      const SolitaireScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F5),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: FreyaNavBar(
        currentIndex: _currentIndex,
        onTap: _goToTab,
        items: _navItems,
      ),
    );
  }
}