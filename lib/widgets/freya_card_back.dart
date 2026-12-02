// lib/widgets/freya_card_back.dart
import 'package:flutter/material.dart';

class FreyaCardBack extends StatelessWidget {
  final double width;
  final double height;

  const FreyaCardBack({
    super.key,
    this.width = 48,
    this.height = 68,
  });

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: crimson.withValues(alpha: 0.45),
          width: 1.1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.5),
          color: const Color(0xFFFCEEEF),
          border: Border.all(
            color: crimson.withValues(alpha: 0.25),
            width: 0.8,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Image.asset(
              'assets/images/freya_queen_logo.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}