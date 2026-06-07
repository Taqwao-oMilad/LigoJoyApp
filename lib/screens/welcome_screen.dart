import 'package:flutter/material.dart';
import 'package:app6/screens/login_screen.dart';
import '../widget/fullscreen_background.dart';
import '../widget/floating_stars_layer.dart';
import '../widget/glowing_title_text.dart';
import '../widget/gradient_button.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
       
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FullscreenBackground(
        imagePath: 'assets/images/welcom.jpg',
        child: Stack(
          children: [
            // طبقة النجوم العائمة
            const FloatingStarsLayer(),

            // المحتوى السفلي
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlowingTitleText(
                    title: 'Learn English',
                    subtitle: 'The Fun Way!',
                    glowAnimation: _glowAnimation,
                  ),
                  const SizedBox(height: 30),
                  GradientButton(
                    label: 'Get Started',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
