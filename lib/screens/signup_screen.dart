import 'package:flutter/material.dart';
import '../screens/welcome_screen.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../services/firebase_service.dart';
import '../widget/gradient_button.dart';
import '../widget/login_field.dart';
import '../widget/signup_title.dart';
import '../widget/gender_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController     = TextEditingController();
  final _ageController      = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController  = TextEditingController();

  String? _selectedGender;
  bool _isLoading       = false;
  bool _obscurePassword = true;
  bool _obscureConfirm  = true;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _goBack() => Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );

  void _goLogin() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );

  Future<void> _register() async {
    final name     = _nameController.text.trim();
    final ageText  = _ageController.text.trim();
    final password = _passwordController.text;
    final confirm  = _confirmController.text;
    final gender   = _selectedGender;

    if (name.isEmpty || ageText.isEmpty ||
        password.isEmpty || confirm.isEmpty) {
      _showError('Please fill in all fields.');
      return;
    }

    if (gender == null) {
      _showError('Please select a gender.');
      return;
    }

    final age = int.tryParse(ageText);
    if (age == null || age < 3 || age > 18) {
      _showError('Please enter a valid age (3–18).');
      return;
    }

    if (password.length < 4) {
      _showError('Password must be at least 4 characters.');
      return;
    }

    if (password != confirm) {
      _showError('Passwords do not match.');
      return;
    }

    setState(() => _isLoading = true);

    final error = await FirebaseService.signUp(
      name: name,
      age: age,
      gender: gender,
      password: password,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      _showError(error);
    } else {
      _showSuccess();
    }
  }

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
  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: Row(
          children: const [
            Icon(Icons.check_circle_outline, color: Color(0xFF6C5CE7)),
            SizedBox(width: 8),
            Text('Welcome!',
                style: TextStyle(
                    color: Color(0xFF1A1A5E),
                    fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          "Your account has been created successfully! Let's start learning 🎉",
          style: TextStyle(fontSize: 15, color: Color(0xFF4A4A7A)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            child: const Text("Let's Go!",
                style: TextStyle(
                    color: Color(0xFF6C5CE7),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _eyeIcon(bool isObscure, VoidCallback onToggle) {
    return IconButton(
      icon: Icon(
        isObscure ? Icons.visibility_off : Icons.visibility,
        color: const Color(0xFF6C5CE7),
      ),
      onPressed: onToggle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── صورة الهيدر ──────────────────────────────────
          Image.asset(
            'assets/images/signup.jpg',
            fit: BoxFit.contain,
            alignment: Alignment.topCenter,
          ),
          // ── تدرج الخلفية ─────────────────────────────────
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x002C1A5E),
                  Color(0x1A2C1A5E),
                  Color(0x802C1A5E),
                  Color(0xD92C1A5E),
                  Color(0xF22C1A5E),
                ],
                stops: [0.0, 0.35, 0.55, 0.75, 1.0],
              ),
            ),
          ),
          // ── المحتوى ──────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),

                  // زر الرجوع
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: _goBack,
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Color(0xFFFFB800),
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  const SignupTitle(),

                  const SizedBox(height: 200),

                  Expanded(
                   child: SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
                        // ① الاسم
                        LoginField(
                          controller: _nameController,
                          hintText: 'Student Name',
                          prefixIcon: Icons.person_outline,
                        ),
                        const SizedBox(height: 12),

                        // ② العمر
                        LoginField(
                          controller: _ageController,
                          hintText: 'Student Age',
                          prefixIcon: Icons.calendar_month,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),

                        // ③ الجنس — أضيف هنا فقط
                        GenderField(
                          selectedGender: _selectedGender,
                          onChanged: (v) =>
                              setState(() => _selectedGender = v),
                        ),
                        const SizedBox(height: 12),

                        // ④ كلمة المرور
                        LoginField(
                          controller: _passwordController,
                          hintText: 'Create Password',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          suffixIcon: _eyeIcon(
                            _obscurePassword,
                            () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // ⑤ تأكيد كلمة المرور
                        LoginField(
                          controller: _confirmController,
                          hintText: 'Confirm Password',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscureConfirm,
                          suffixIcon: _eyeIcon(
                            _obscureConfirm,
                            () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // زر التسجيل
                        _isLoading
                            ? const CircularProgressIndicator(
                                color: Color(0xFFFFD93D))
                            : GradientButton(
                                label: 'Register and Learn',
                                onTap: _register,
                                width: double.infinity,
                                verticalPadding: 18,
                                borderRadius: 30,
                                gradientColors: const [
                                  Color(0xFFFFD93D),
                                  Color(0xFFFFB800),
                                  Color(0xFFFF9500),
                                ],
                                shadowColor: Color(0xFFFFB800),
                                textColor: Color(0xFF4A3B14),
                              ),
                        const SizedBox(height: 20),

                        GestureDetector(
                          onTap: _goLogin,
                          child: const Text(
                            'Already have an account? Login',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white54,
                              shadows: [
                                Shadow(
                                  color: Color(0x66FFFFFF),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
              )
              ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}