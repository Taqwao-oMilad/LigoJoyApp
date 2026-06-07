import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const LingoJoyApp());
}

class LingoJoyApp extends StatelessWidget {
  const LingoJoyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LingoJoy',
      theme: ThemeData(
        fontFamily: 'Segoe UI',
      ),
      home: const WelcomeScreen(),
    );
  }
}