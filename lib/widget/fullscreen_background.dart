import 'package:flutter/material.dart';

/// خلفية شاشة كاملة (صورة + تدرج داكن علوي/سفلي) قابلة لإعادة الاستخدام.
///
/// Parameters:
/// - [imagePath]      : مسار الصورة في assets (مثال: 'assets/images/welcom.jpg')
/// - [child]          : المحتوى المعروض فوق الخلفية
/// - [gradientColors] : قائمة ألوان التدرج الداكن (افتراضي ألوان WelcomeScreen)
/// - [gradientStops]  : نقاط توقف التدرج (افتراضي [0.0, 0.55, 0.70, 0.85, 1.0])
/// - [gradientBegin]  : اتجاه بداية التدرج (افتراضي Alignment.topCenter)
/// - [gradientEnd]    : اتجاه نهاية التدرج (افتراضي Alignment.bottomCenter)
class FullscreenBackground extends StatelessWidget {
  final String imagePath;
  final Widget child;
  final List<Color>? gradientColors;
  final List<double>? gradientStops;
  final AlignmentGeometry gradientBegin;
  final AlignmentGeometry gradientEnd;

  const FullscreenBackground({
    super.key,
    required this.imagePath,
    required this.child,
    this.gradientColors,
    this.gradientStops,
    this.gradientBegin = Alignment.topCenter,
    this.gradientEnd = Alignment.bottomCenter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ??
        [
          Colors.transparent,
          Colors.transparent,
          const Color(0xFF2C1A5E).withOpacity(0.4),
          const Color(0xFF2C1A5E).withOpacity(0.85),
          const Color(0xFF2C1A5E).withOpacity(0.95),
        ];

    const stops = [0.0, 0.55, 0.70, 0.85, 1.0];

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          // طبقة التدرج الداكن
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: gradientBegin,
                end: gradientEnd,
                colors: colors,
                stops: gradientStops ?? stops,
              ),
            ),
          ),
          // المحتوى
          child,
        ],
      ),
    );
  }
}
