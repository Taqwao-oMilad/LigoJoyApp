import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

/// نص "Don't have an account? Sign Up" بـ Static Glow — بدون أي أنيميشن
class SignUpPrompt extends StatelessWidget {
  final VoidCallback onSignUpTap;

  const SignUpPrompt({super.key, required this.onSignUpTap});

  static const _primaryColor = Color(0xFF6C5CE7);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: "Don't have an account? ",
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
            children: [
              TextSpan(
                text: 'Sign Up',
                recognizer: TapGestureRecognizer()..onTap = onSignUpTap,
                style: const TextStyle(
                  color: _primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  shadows: [
                    // Static Glow — لا يُستهلك أي معالج
                    Shadow(
                      color: Color(0x66836FFF), // 0x66 = 40% opacity
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // خط توهج ثابت بدلاً من AnimatedContainer المتحرك
        Container(
          width: 60,
          height: 2,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0x4DFFD700), // 30% opacity
                Color(0xFFFFD700),
                Color(0x4DFFD700),
              ],
            ),
            borderRadius: BorderRadius.circular(1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x99FFD700), // 60% opacity
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}