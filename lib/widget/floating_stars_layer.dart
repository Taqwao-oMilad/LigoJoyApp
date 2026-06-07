import 'package:flutter/material.dart';
import 'twinkle_star.dart';

/// طبقة النجوم العائمة المتوهجة المنتشرة على الشاشة.
///
/// Parameters:
/// - [starPositions] : قائمة بمواضع النجوم (top/left كنسبة 0.0–1.0) وتأخير كل نجمة.
///                     إذا تُركت فارغة تُستخدم المواضع الافتراضية للـ WelcomeScreen.
/// - [starColor]     : لون النجوم (افتراضي Color(0xFFFFD93D))
/// - [starSize]      : حجم كل نجمة بالبكسل (افتراضي 4)
class FloatingStarsLayer extends StatelessWidget {
  final List<Map<String, double>>? starPositions;
  final Color starColor;
  final double starSize;

  const FloatingStarsLayer({
    super.key,
    this.starPositions,
    this.starColor = const Color(0xFFFFD93D),
    this.starSize = 4,
  });

  static const List<Map<String, double>> _defaultPositions = [
    {'top': 0.10, 'left': 0.15, 'delay': 0.0},
    {'top': 0.20, 'left': 0.80, 'delay': 0.5},
    {'top': 0.35, 'left': 0.10, 'delay': 1.0},
    {'top': 0.15, 'left': 0.70, 'delay': 1.5},
    {'top': 0.45, 'left': 0.85, 'delay': 0.3},
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final positions = starPositions ?? _defaultPositions;

    return Stack(
      children: positions.map((star) {
        return Positioned(
          top: star['top']! * size.height,
          left: star['left']! * size.width,
          child: TwinkleStar(
            delay: star['delay'] ?? 0.0,
            color: starColor,
            size: starSize,
          ),
        );
      }).toList(),
    );
  }
}
