import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/admin_login_screen.dart';
import '../services/firebase_service.dart';
import '../widget/gradient_button.dart';
import '../widget/login_field.dart';
import '../widget/sign_up_prompt.dart';
import '../widget/login_title.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController     = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading           = false;
  bool _adminHover          = false;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final name     = _nameController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || password.isEmpty) {
      _showError('Please fill in all fields.');
      return;
    }

    setState(() => _isLoading = true);

    final error = await FirebaseService.loginByName(
      name: name,
      password: password,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      _showError(error);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  void _goToAdminLogin() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
      );

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: Row(
          children: const [
            Icon(Icons.error_outline, color: Color(0xFF6C5CE7)),
            SizedBox(width: 8),
            Text('Oops!',
                style: TextStyle(
                    color: Color(0xFF1A1A5E),
                    fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(msg,
            style: const TextStyle(
                fontSize: 15, color: Color(0xFF4A4A7A))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK',
                style: TextStyle(
                    color: Color(0xFF6C5CE7),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _goToSignUp() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SignupScreen()),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── الخلفية ─────────────────────────────────────
          Image.asset(
            'assets/images/loogin.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          // ── المحتوى ─────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

                  const LoginTitle(),

                  const SizedBox(height: 300),

                  // حقل الاسم
                  LoginField(
                    controller: _nameController,
                    hintText: 'Student Name',
                    prefixIcon: Icons.school_outlined,
                  ),
                  const SizedBox(height: 16),

                  // حقل الباسورد
                  LoginField(
                    controller: _passwordController,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                  ),
                  const SizedBox(height: 30),

                  // زر الدخول
                  _isLoading
                      ? const CircularProgressIndicator(
                          color: Color(0xFF6C5CE7))
                      : GradientButton(
                          label: 'Log In',
                          onTap: _login,
                          width: double.infinity,
                          verticalPadding: 18,
                          borderRadius: 30,
                          gradientColors: const [
                            Color(0xFF6C5CE7),
                            Color(0xFF8B7CF7),
                          ],
                          shadowColor: Color(0xFF6C5CE7),
                          textColor: Colors.white,
                        ),
                  const SizedBox(height: 40),

                  // نص Sign Up
                  SignUpPrompt(onSignUpTap: _goToSignUp),

                  const SizedBox(height: 8),

                  // ── Admin Login ──
                  MouseRegion(
                    onEnter: (_) => setState(() => _adminHover = true),
                    onExit:  (_) => setState(() => _adminHover = false),
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: _goToAdminLogin,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          color: const Color(0xFFA29BFE),
                          fontSize: _adminHover ? 16 : 15,
                          fontWeight: FontWeight.w600,
                          decoration: _adminHover
                              ? TextDecoration.underline
                              : TextDecoration.none,
                          decorationColor: const Color(0xFFA29BFE),
                          shadows: [
                            Shadow(
                              color: _adminHover
                                  ? const Color(0x886C5CE7)
                                  : const Color(0x336C5CE7),
                              blurRadius: _adminHover ? 12 : 6,
                            ),
                          ],
                        ),
                        child: const Text('Admin Login'),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}