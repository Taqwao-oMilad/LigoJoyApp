import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────────────────────
/// AppField — حقل إدخال موحّد يُستخدم في جميع الشاشات
/// (Login / SignUp / EditProfile)
/// ─────────────────────────────────────────────────────────────
///
/// مثال:
/// ```dart
/// AppField(
///   controller: _nameController,
///   hintText: 'Student Name',
///   prefixIcon: Icons.person_outline,
/// )
/// AppField(
///   controller: _passwordController,
///   hintText: 'Password',
///   prefixIcon: Icons.lock_outline,
///   isPassword: true,
/// )
/// ```
class AppField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final TextInputType keyboardType;

  /// اجعله true لحقول الباسورد — يضيف زر العين تلقائياً
  final bool isPassword;

  /// suffixIcon مخصص (اختياري، يُستخدم بدلاً من زر العين)
  final Widget? suffixIcon;

  /// لون رئيسي مخصص (افتراضي: بنفسجي التطبيق)
  final Color? primaryColor;

  /// خلفية الحقل (افتراضي: أبيض)
  final Color? fillColor;

  const AppField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.suffixIcon,
    this.primaryColor,
    this.fillColor,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _isFocused = false;
  bool _obscure = true; // يُستخدم فقط عندما isPassword = true

  Color get _primary =>
      widget.primaryColor ?? const Color(0xFF6C5CE7);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: widget.fillColor ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFocused ? _primary : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(_isFocused ? 0.25 : 0.08),
            blurRadius: _isFocused ? 18 : 10,
            offset: const Offset(0, 4),
            spreadRadius: _isFocused ? 2 : 0,
          ),
        ],
      ),
      child: Focus(
        onFocusChange: (hasFocus) =>
            setState(() => _isFocused = hasFocus),
        child: TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.isPassword ? _obscure : false,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF1A1A5E),
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
            ),
            prefixIcon: Icon(widget.prefixIcon, color: _primary),
            // إذا isPassword أضف زر العين، وإلا استخدم suffixIcon الخارجي
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: _primary,
                    ),
                    onPressed: () =>
                        setState(() => _obscure = !_obscure),
                  )
                : widget.suffixIcon,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 18,
            ),
          ),
        ),
      ),
    );
  }
}