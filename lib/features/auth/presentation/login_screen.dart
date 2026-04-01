import 'package:flutter/material.dart';
import 'package:service/features/admin/presentation/admin_screen.dart';
import 'package:service/features/auth/data/auth_api_service.dart';
import 'package:service/features/auth/presentation/forgot_password_screen.dart';
import 'package:service/features/auth/presentation/signup_screen.dart';
import 'package:service/features/user/data/user_profile_store.dart';
import 'package:service/features/user/presentation/user_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthApiService _api = AuthApiService();

  String? _errorText;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorText = 'Enter email and password.';
      });
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {
      final result = await _api.login(email: email, password: password);

      final user = result['user'] as Map<String, dynamic>? ?? {};
      final role = (user['role'] as String? ?? 'user').toLowerCase();

      final rawUserId = user['id'];
      final userId = rawUserId is int
          ? rawUserId
          : int.tryParse('${rawUserId ?? ''}');

      await UserProfileStore.instance.setLoggedInUser(
        userId: userId,
        name: user['name'] as String? ?? '',
        email: user['email'] as String? ?? email,
        phone: user['phone'] as String? ?? '',
      );

      if (!mounted) return;

      final Widget destination = role == 'admin'
          ? const AdminScreen()
          : const UserScreen();

      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => destination));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = '$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _LoginBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 42,
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _LoginHero(),
                    const SizedBox(height: 24),
                    _LoginCard(
                      emailController: _emailController,
                      passwordController: _passwordController,
                      errorText: _errorText,
                      onLogin: _handleLogin,
                      isLoading: _isLoading,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF2697FF), Color(0xFFB92DFF)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8E51FF).withValues(alpha: 0.45),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/service logo.jpg',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Welcome Back',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Login to track repairs, manage bookings,\nand connect with support instantly.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.82),
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.emailController,
    required this.passwordController,
    required this.errorText,
    required this.onLogin,
    required this.isLoading,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? errorText;
  final Future<void> Function() onLogin;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF28114F).withValues(alpha: 0.96),
            const Color(0xFF110B28).withValues(alpha: 0.98),
          ],
        ),
        border: Border.all(
          color: const Color(0xFFB14EFF).withValues(alpha: 0.7),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB14EFF).withValues(alpha: 0.18),
            blurRadius: 22,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Login',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use your email and password to continue.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          const SizedBox(height: 24),
          _NeonField(
            controller: emailController,
            label: 'Email Address',
            hint: 'you@example.com',
            icon: Icons.mail_outline_rounded,
          ),
          const SizedBox(height: 16),
          _NeonField(
            controller: passwordController,
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
            obscureText: true,
          ),
          if (errorText != null) ...[
            const SizedBox(height: 14),
            Text(
              errorText!,
              style: const TextStyle(
                color: Color(0xFFFF8DAE),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                );
              },
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: Color(0xFF8DD8FF),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _PrimaryLoginButton(
            onPressed: isLoading ? null : onLogin,
            label: isLoading ? 'Logging in...' : 'Login',
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 14,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignUpScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    color: Color(0xFFFF7BC0),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NeonField extends StatelessWidget {
  const _NeonField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.42)),
            prefixIcon: Icon(icon, color: const Color(0xFF7CEBFF)),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.06),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: const Color(0xFF4AA1FF).withValues(alpha: 0.35),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: Color(0xFFB14EFF),
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrimaryLoginButton extends StatelessWidget {
  const _PrimaryLoginButton({required this.onPressed, required this.label});

  final Future<void> Function()? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [Color(0xFF2697FF), Color(0xFFB92DFF)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8E51FF).withValues(alpha: 0.38),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: onPressed == null ? null : () => onPressed!(),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginBackground extends StatelessWidget {
  const _LoginBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: const [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.85, -0.95),
              radius: 1.45,
              colors: [Color(0xFF1C0E3D), Color(0xFF09061A)],
            ),
          ),
        ),
        Positioned(
          top: -40,
          right: -50,
          child: _LoginGlow(color: Color(0x40FF4FA8), size: 280),
        ),
        Positioned(
          left: -70,
          bottom: 120,
          child: _LoginGlow(color: Color(0x403685FF), size: 250),
        ),
        Positioned(
          right: 10,
          bottom: 200,
          child: _LoginGlow(color: Color(0x30FF7A45), size: 220),
        ),
        _LoginSparkles(),
      ],
    );
  }
}

class _LoginGlow extends StatelessWidget {
  const _LoginGlow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      ),
    );
  }
}

class _LoginSparkles extends StatelessWidget {
  const _LoginSparkles();

  @override
  Widget build(BuildContext context) {
    const sparkles = [
      (0.12, 0.18, 5.0),
      (0.84, 0.16, 3.5),
      (0.18, 0.62, 4.0),
      (0.70, 0.72, 5.0),
      (0.54, 0.32, 3.0),
      (0.80, 0.48, 4.0),
      (0.38, 0.86, 4.0),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            for (final sparkle in sparkles)
              Positioned(
                left: constraints.maxWidth * sparkle.$1,
                top: constraints.maxHeight * sparkle.$2,
                child: Container(
                  width: sparkle.$3,
                  height: sparkle.$3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFF8CF3).withValues(alpha: 0.82),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6EA8FF).withValues(alpha: 0.45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
