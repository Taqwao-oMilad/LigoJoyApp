import 'package:flutter/material.dart';

/// عنوان شاشة التسجيل — Static Glow فقط، بدون أي AnimationController
class SignupTitle extends StatelessWidget {
  const SignupTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Create Account!',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            // توهج ثابت بـ shadows بدلاً من Stack مزدوج
            // (النص أبيض على خلفية داكنة لا يحتاج طبقتين)
            shadows: [
              Shadow(
                blurRadius: 18,
                color: Color(0x99FFFFFF), // 60% white glow
                offset: Offset(0, 0),
              ),
              Shadow(
                blurRadius: 8,
                color: Color(0x4DA29BFE), // لمسة بنفسجية خفيفة
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Join our fun learning journey!',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.white70,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}