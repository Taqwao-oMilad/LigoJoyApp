import 'package:flutter/material.dart';

/// نص عنوان رئيسي + نص فرعي بتأثير توهج (glow) متحرك ومحمي من الانهيار.
class GlowingTitleText extends StatelessWidget {
  final String title;
  final String subtitle;
  final Animation<double> glowAnimation;
  final double titleFontSize;
  final double subtitleFontSize;
  final Color titleColor;
  final Color subtitleColor;

  const GlowingTitleText({
    super.key,
    required this.title,
    required this.subtitle,
    required this.glowAnimation,
    this.titleFontSize = 37,
    this.subtitleFontSize = 24,
    this.titleColor = Colors.white,
    this.subtitleColor = const Color(0xFFF0E6FF),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: glowAnimation,
      builder: (context, child) {
        // 🛡️ درع الحماية: يمنع القيمة من أن تصبح سالبة نهائياً مهما كانت حركة الـ Curve عنيفة أو مرتدة
        final double glowOpacity = glowAnimation.value.clamp(0.0, 1.0);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: titleColor,
                fontSize: titleFontSize,
                fontWeight: FontWeight.w700,
                shadows: [
                  Shadow(
                    color: Colors.white.withOpacity(0.8 * glowOpacity),
                    blurRadius: 15.0, // تحويلها لـ double صريح لسلامة محرك الويب
                  ),
                  Shadow(
                    color: Colors.white.withOpacity(0.5 * glowOpacity),
                    blurRadius: 30.0,
                  ),
                  const Shadow(
                    color: Colors.black26,
                    blurRadius: 8.0,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: subtitleColor,
                fontSize: subtitleFontSize,
                fontWeight: FontWeight.w500,
                shadows: [
                  Shadow(
                    color: Colors.white.withOpacity(0.6 * glowOpacity),
                    blurRadius: 12.0,
                  ),
                  const Shadow(
                    color: Colors.black,
                    blurRadius: 6.0,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}