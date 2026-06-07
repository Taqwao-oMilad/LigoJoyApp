import 'package:flutter/material.dart';

/// زر بتدرج لوني مخصص قابل للاستخدام في جميع الشاشات.
///
/// Parameters:
/// - [label]          : نص الزر (مثال: 'Get Started')
/// - [onTap]          : دالة تُنفَّذ عند الضغط
/// - [width]          : عرض الزر (افتراضي 300)
/// - [verticalPadding]: حشوة عمودية (افتراضي 16)
/// - [borderRadius]   : نصف قطر الحواف (افتراضي 30)
/// - [gradientColors] : قائمة ألوان التدرج (افتراضي الذهبي الأصفر)
/// - [gradientBegin]  : اتجاه بداية التدرج (افتراضي topLeft)
/// - [gradientEnd]    : اتجاه نهاية التدرج (افتراضي bottomRight)
/// - [shadowColor]    : لون الظل (افتراضي Color(0xFFFFB800))
/// - [textColor]      : لون النص (افتراضي Color(0xFF4A3B14))
/// - [fontSize]       : حجم خط النص (افتراضي 20)
/// - [fontWeight]     : وزن الخط (افتراضي FontWeight.w700)
/// - [letterSpacing]  : تباعد الأحرف (افتراضي 0.5)
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final double width;
  final double verticalPadding;
  final double borderRadius;
  final List<Color> gradientColors;
  final AlignmentGeometry gradientBegin;
  final AlignmentGeometry gradientEnd;
  final Color shadowColor;
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final double letterSpacing;

  const GradientButton({
    super.key,
    required this.label,
    required this.onTap,
    this.width = 300,
    this.verticalPadding = 16,
    this.borderRadius = 30,
    this.gradientColors = const [
      Color(0xFFFFD93D),
      Color(0xFFFFB800),
      Color(0xFFFF9500),
    ],
    this.gradientBegin = Alignment.topLeft,
    this.gradientEnd = Alignment.bottomRight,
    this.shadowColor = const Color(0xFFFFB800),
    this.textColor = const Color(0xFF4A3B14),
    this.fontSize = 20,
    this.fontWeight = FontWeight.w700,
    this.letterSpacing = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: gradientBegin,
            end: gradientEnd,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontWeight: fontWeight,
            letterSpacing: letterSpacing,
          ),
        ),
      ),
    );
  }
}
