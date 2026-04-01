import 'package:flutter/material.dart';
import 'package:service/features/onboarding/presentation/welcome_screen.dart';

class ServiceApp extends StatelessWidget {
  const ServiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF09061A);
    const primaryGlow = Color(0xFF8C4BFF);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Service',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: const ColorScheme.dark(
          primary: primaryGlow,
          secondary: Color(0xFF2DA8FF),
          surface: Color(0xFF171133),
        ),
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            fontSize: 28,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: Color(0xFFF4EEFF),
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFFE9DBFF),
          ),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}
