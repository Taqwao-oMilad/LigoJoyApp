import 'package:flutter/material.dart';

/// زر الرجوع الأصفر المشترك — استخدمه في أي صفحة بدل تكرار الكود
///
/// مثال الاستخدام:
/// ```dart
/// Row(
///   children: [
///     const CustomBackButton(),
///     const Spacer(),
///     const Text('Profile', style: ...),
///     const Spacer(),
///     const SizedBox(width: 44), // لموازنة الـ Row
///   ],
/// )
/// ```
class CustomBackButton extends StatefulWidget {
  /// إذا أردت تنفيذ action مخصص بدل Navigator.pop العادي
  final VoidCallback? onTap;

  const CustomBackButton({super.key, this.onTap});

  @override
  State<CustomBackButton> createState() => _CustomBackButtonState();
}

class _CustomBackButtonState extends State<CustomBackButton> {
  bool _isHovering = false;

  void _handleTap() {
    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isHovering
                  ? [const Color(0xFFFFE55C), const Color(0xFFFFC833)]
                  : [const Color(0xFFFFD93D), const Color(0xFFFFB800)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFB800)
                    .withOpacity(_isHovering ? 0.6 : 0.4),
                blurRadius: _isHovering ? 15 : 10,
                spreadRadius: _isHovering ? 2 : 1,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          transform: Matrix4.identity()
            ..translate(0.0, _isHovering ? -2.0 : 0.0, 0.0),
          child: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF4A3B14),
            size: 22,
          ),
        ),
      ),
    );
  }
}

/// شريط العنوان الجاهز: زر رجوع + عنوان في المنتصف
///
/// مثال الاستخدام:
/// ```dart
/// AppTopBar(title: 'Profile')
/// AppTopBar(title: 'Edit Profile', onBack: () { ... })
/// ```
class AppTopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  /// Widget اختياري يظهر على اليمين (مثل أيقونة settings)
  final Widget? trailing;

  const AppTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CustomBackButton(onTap: onBack),
        const Spacer(),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1A1A5E),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        const Spacer(),
        // يحافظ على توازن الـ Row مع عرض زر الرجوع (10+10+22 = 42 ≈ 44)
        SizedBox(width: 44, child: trailing),
      ],
    );
  }
}