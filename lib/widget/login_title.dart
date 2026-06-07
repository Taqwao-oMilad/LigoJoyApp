import 'package:flutter/material.dart';

/// عنوان شاشة اللوجن — Static Glow بدون أي AnimationController
class LoginTitle extends StatelessWidget {
  const LoginTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // طبقة التوهج + النص الحقيقي في Stack واحد
        Stack(
          alignment: Alignment.center,
          children: [
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Color(0x4D6C5CE7), // 30% opacity static glow
                shadows: [
                  Shadow(
                    blurRadius: 20,
                    color: Color(0x806C5CE7), // 50%
                    offset: Offset(0, 0),
                  ),
                ],
              ),
            ),
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFF6C5CE7),
              Color(0xFFA29BFE),
              Color(0xFF6C5CE7),
            ],
            stops: [0.0, 0.5, 1.0],
          ).createShader(bounds),
          child: const Text(
            "Let's continue your learning adventure",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}