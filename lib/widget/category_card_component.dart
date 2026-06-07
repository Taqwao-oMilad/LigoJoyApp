import 'package:flutter/material.dart';

/// بطاقة الفئة الموحدة — تُستخدم في Explore, Fun, Stories
class CategoryCardComponent extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color color;
  final Color textColor;
  final Color iconColor;
  final String image;
  final VoidCallback? onTap;
  final double width;

  const CategoryCardComponent({
    super.key,
    required this.title,
    this.subtitle,
    required this.color,
    required this.textColor,
    required this.iconColor,
    required this.image,
    this.onTap,
    this.width = 150,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0x0A000000)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: SafeImage(path: image, height: 74)),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: textColor.withOpacity(0.82),
                ),
              ),
            ],
            const Spacer(),
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
/// صورة آمنة مع Fallback — قابلة للاستخدام في أي شاشة
// ─────────────────────────────────────────────────────────────
class SafeImage extends StatelessWidget {
  final String path;
  final double? height;
  final double? width;

  const SafeImage({super.key, required this.path, this.height, this.width});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      height: height,
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Container(
        height: height ?? 50,
        width: width ?? 50,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.image_not_supported, color: Colors.grey[400]),
      ),
    );
  }
}