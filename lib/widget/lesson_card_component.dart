import 'package:flutter/material.dart';

class LessonCardComponent extends StatelessWidget {
  final String title;
  final int lessonsCount;
  final Color backgroundColor;
  final String imagePath;
  final VoidCallback onTap;

  const LessonCardComponent({
    super.key,
    required this.title,
    required this.lessonsCount,
    required this.backgroundColor,
    required this.imagePath,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8), // مسافة عمودية نظيفة ومتناسقة
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(24), // حواف دائرية ناعمة جداً للأطفال
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000), // ظل ناعم وخفيف جداً يبرز الطابع الطفولي للباستيل
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // الحاضن المخصص للصورة الكرتونية لمنع مشاكل العرض والتمدد
            // بدل SafeImage القديمة
Container(
  width: 100,
  height: 100,
  padding: const EdgeInsets.all(4),
  child: imagePath.startsWith('http')
      ? ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            imagePath,
            height: 90,
            width: 90,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.image_not_supported,
              color: Color(0xFF1E1B4B),
              size: 40,
            ),
          ),
        )
      : SafeImage(path: imagePath, height: 90, width: 90),
),
            const SizedBox(width: 16),
            
            // النصوص الداخلية بالألوان الداكنة عالية التباين (تطابق لقطة التصميم المطلوبة)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E1B4B), // الكحلي الداكن لسهولة القراءة
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$lessonsCount Lessons',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569), // لون فرعي متناسق
                    ),
                  ),
                ],
              ),
            ),
            
            // السهم الجانبي الكرتوني الموجه للأمام باللون الداكن المتناسق
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFF1E1B4B),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// أداة حماية وعرض الصور الكرتونية لمنع أي تجميد مستقبلي في حال غياب الملف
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
          color: Colors.white.withOpacity(0.4),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.image_not_supported, color: Color(0xFF1E1B4B), size: 24),
      ),
    );
  }
}