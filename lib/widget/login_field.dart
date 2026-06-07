import 'package:flutter/material.dart';

class LoginField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final bool isPassword; // ← أضفناه فقط

  const LoginField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.obscureText  = false,
    this.suffixIcon,
    this.isPassword   = false, // ← أضفناه فقط
  });

  @override
  State<LoginField> createState() => _LoginFieldState();
}

class _LoginFieldState extends State<LoginField> {
  bool _isFocused = false;
  bool _obscure   = true; // ← أضفناه فقط، للتحكم الداخلي

  static const _primaryColor = Color(0xFF6C5CE7);

  @override
  Widget build(BuildContext context) {
    // إذا isPassword استخدم _obscure الداخلي، وإلا استخدم obscureText الخارجي
    final isObscured = widget.isPassword ? _obscure : widget.obscureText;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFocused ? _primaryColor : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(_isFocused ? 0.3 : 0.1),
            blurRadius: _isFocused ? 20 : 10,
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
          obscureText: isObscured,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF1A1A5E),
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle:
                TextStyle(color: Colors.grey[400], fontSize: 16),
            prefixIcon:
                Icon(widget.prefixIcon, color: _primaryColor),
            // إذا isPassword أضف زر العين تلقائياً
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: _primaryColor,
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