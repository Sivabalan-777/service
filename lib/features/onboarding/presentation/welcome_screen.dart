import 'package:flutter/material.dart';
import 'package:service/features/auth/presentation/login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const pages = [
    _PageData(
      title: 'Welcome to Mobile\n Service',
      description:
          'Efficiently manage mobile repair and\n service tasks.',
      cardStart: Color(0xFF34105E),
      cardEnd: Color(0xFF180C35),
      borderGlow: Color(0xFFFF4FD8),
      accent: Color(0xFF76F4FF),
      buttonColors: [Color(0xFF239BFF), Color(0xFFB92DFF)],
      artwork: _ArtworkKind.welcome,
    ),
    _PageData(
      title: 'Track Every Repair Live',
      description:
          'Follow device updates, service history,and status changes in one place.',
      cardStart: Color(0xFF101B72),
      cardEnd: Color(0xFF121139),
      borderGlow: Color(0xFF4A75FF),
      accent: Color(0xFF76F4FF),
      buttonColors: [Color(0xFF239BFF), Color(0xFF6A4DFF)],
      artwork: _ArtworkKind.track,
    ),
    _PageData(
      title: 'Fast Support\nFor Customers',
      description:
          'Handle bookings, talk to technicians,\nand deliver a smoother service\nexperience.',
      cardStart: Color(0xFF55103A),
      cardEnd: Color(0xFF29102F),
      borderGlow: Color(0xFFFF5E8A),
      accent: Color(0xFFFFC15A),
      buttonColors: [Color(0xFFFF9748), Color(0xFFFF4B94)],
      artwork: _ArtworkKind.support,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentIndex >= pages.length - 1) return;
    _pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _CosmicBackground(),
          SafeArea(
            child: PageView.builder(
              controller: _pageController,
              itemCount: pages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final page = pages[index];
                final isLastPage = index == pages.length - 1;

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                  child: _NeonCard(
                    data: page,
                    isLastPage: isLastPage,
                    onNext: _nextPage,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonCard extends StatelessWidget {
  const _NeonCard({
    required this.data,
    required this.isLastPage,
    required this.onNext,
  });

  final _PageData data;
  final bool isLastPage;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            data.cardStart.withValues(alpha: 0.96),
            const Color(0xFF120B27),
            data.cardEnd.withValues(alpha: 0.98),
          ],
        ),
        border: Border.all(
          color: data.borderGlow.withValues(alpha: 0.9),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: data.borderGlow.withValues(alpha: 0.22),
            blurRadius: 26,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            Positioned(
              right: -35,
              top: 26,
              child: _GlowOrb(color: data.borderGlow.withValues(alpha: 0.18), size: 180),
            ),
            Positioned(
              left: -40,
              bottom: 120,
              child: _GlowOrb(color: data.accent.withValues(alpha: 0.16), size: 170),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.title, style: theme.textTheme.displaySmall),
                  const SizedBox(height: 18),
                  Text(data.description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Center(
                      child: _ArtworkScene(data: data),
                    ),
                  ),
                  const SizedBox(height: 18),
                  isLastPage
                      ? _ActionButton(
                          label: 'Get Started',
                          colors: data.buttonColors,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                        )
                      : Align(
                          alignment: Alignment.center,
                          child: _ActionButton(
                            label: 'Next >',
                            colors: data.buttonColors,
                            width: 220,
                            onPressed: onNext,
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

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.colors,
    required this.onPressed,
    this.width,
  });

  final String label;
  final List<Color> colors;
  final VoidCallback onPressed;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      width: width,
      height: 62,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(colors: colors),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.38),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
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

    if (width == null) return SizedBox(width: double.infinity, child: button);
    return button;
  }
}

class _ArtworkScene extends StatelessWidget {
  const _ArtworkScene({required this.data});

  final _PageData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 360,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _OrbitRings(glow: data.borderGlow),
          Positioned(
            bottom: 28,
            child: Container(
              width: 238,
              height: 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: [
                    data.accent.withValues(alpha: 0.9),
                    data.borderGlow,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: data.borderGlow.withValues(alpha: 0.45),
                    blurRadius: 18,
                  ),
                ],
              ),
            ),
          ),
          if (data.artwork == _ArtworkKind.welcome) ...[
            Positioned(
              left: 16,
              top: 92,
              child: _OrbitBubble(icon: Icons.build_rounded, color: data.borderGlow),
            ),
            Positioned(
              right: 20,
              top: 138,
              child: _OrbitBubble(icon: Icons.check_circle_rounded, color: data.borderGlow),
            ),
            Positioned(
              left: 10,
              bottom: 60,
              child: _OrbitBubble(icon: Icons.shield_outlined, color: data.accent),
            ),
            Positioned(
              right: 18,
              bottom: 58,
              child: _OrbitBubble(icon: Icons.favorite_rounded, color: data.borderGlow),
            ),
            _PhoneMockup(
              angle: -0.08,
              glow: data.borderGlow,
              accent: data.accent,
              footerLabel: 'Secure',
              icon: Icons.phonelink_lock_rounded,
            ),
          ],
          if (data.artwork == _ArtworkKind.track) ...[
            Positioned(
              left: 18,
              top: 88,
              child: _OrbitBubble(icon: Icons.settings_rounded, color: data.accent),
            ),
            Positioned(
              right: 18,
              top: 132,
              child: _OrbitBubble(icon: Icons.check_circle_outline_rounded, color: data.borderGlow),
            ),
            Positioned(
              left: 22,
              bottom: 68,
              child: _OrbitBubble(icon: Icons.swap_horiz_rounded, color: data.accent),
            ),
            Positioned(
              right: 14,
              bottom: 76,
              child: _OrbitBubble(icon: Icons.auto_awesome_rounded, color: data.borderGlow),
            ),
            _PhoneMockup(
              angle: -0.10,
              glow: data.borderGlow,
              accent: data.accent,
              footerLabel: 'In Progress',
              secondaryLabel: 'Progress',
              icon: Icons.build_circle_outlined,
            ),
          ],
          if (data.artwork == _ArtworkKind.support) ...[
            Positioned(
              left: 20,
              top: 92,
              child: _OrbitBubble(icon: Icons.lock_rounded, color: data.borderGlow),
            ),
            Positioned(
              right: 12,
              top: 130,
              child: _OrbitBubble(icon: Icons.favorite_rounded, color: data.borderGlow),
            ),
            Positioned(
              left: 18,
              bottom: 66,
              child: _OrbitBubble(icon: Icons.location_on_rounded, color: data.borderGlow),
            ),
            Positioned(
              right: 16,
              bottom: 62,
              child: _OrbitBubble(icon: Icons.check_rounded, color: data.accent),
            ),
            _PhoneMockup(
              angle: -0.06,
              glow: data.borderGlow,
              accent: data.accent,
              customContent: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.support_agent_rounded,
                    size: 84,
                    color: data.accent,
                  ),
                  const SizedBox(height: 22),
                  const Icon(
                    Icons.security_rounded,
                    size: 44,
                    color: Color(0xFFFF6F91),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhoneMockup extends StatelessWidget {
  const _PhoneMockup({
    required this.angle,
    required this.glow,
    required this.accent,
    this.icon,
    this.footerLabel,
    this.secondaryLabel,
    this.customContent,
  });

  final double angle;
  final Color glow;
  final Color accent;
  final IconData? icon;
  final String? footerLabel;
  final String? secondaryLabel;
  final Widget? customContent;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 184,
        height: 292,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF191531), Color(0xFF090A18)],
          ),
          border: Border.all(color: glow.withValues(alpha: 0.95), width: 2.2),
          boxShadow: [
            BoxShadow(
              color: glow.withValues(alpha: 0.34),
              blurRadius: 22,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0916),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const Spacer(),
              customContent ??
                  Icon(
                    icon,
                    size: 88,
                    color: accent,
                  ),
              const Spacer(),
              if (footerLabel != null)
                Container(
                  width: 128,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: accent.withValues(alpha: 0.14),
                    border: Border.all(color: glow.withValues(alpha: 0.85)),
                  ),
                  child: Text(
                    footerLabel!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (secondaryLabel != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: 118,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: glow.withValues(alpha: 0.16),
                  ),
                  child: Text(
                    secondaryLabel!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitBubble extends StatelessWidget {
  const _OrbitBubble({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.10),
        border: Border.all(color: color.withValues(alpha: 0.70)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.22),
            blurRadius: 14,
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _OrbitRings extends StatelessWidget {
  const _OrbitRings({required this.glow});

  final Color glow;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(280, 280),
      painter: _OrbitPainter(glow: glow),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({required this.glow});

  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = glow.withValues(alpha: 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, size.width * 0.34, paint);
    canvas.drawCircle(center, size.width * 0.46, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CosmicBackground extends StatelessWidget {
  const _CosmicBackground();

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
              colors: [
                Color(0xFF1C0E3D),
                Color(0xFF09061A),
              ],
            ),
          ),
        ),
        Positioned(
          top: -30,
          right: -70,
          child: _GlowOrb(
            color: Color(0x40FF4FA8),
            size: 300,
          ),
        ),
        Positioned(
          left: -60,
          bottom: 120,
          child: _GlowOrb(
            color: Color(0x403685FF),
            size: 260,
          ),
        ),
        Positioned(
          right: 20,
          bottom: 160,
          child: _GlowOrb(
            color: Color(0x30FF7A45),
            size: 220,
          ),
        ),
        _Sparkles(),
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.color,
    required this.size,
  });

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
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _Sparkles extends StatelessWidget {
  const _Sparkles();

  @override
  Widget build(BuildContext context) {
    const sparkles = [
      (0.12, 0.21, 5.0),
      (0.81, 0.18, 3.0),
      (0.22, 0.66, 4.0),
      (0.72, 0.73, 6.0),
      (0.56, 0.42, 3.5),
      (0.88, 0.54, 4.0),
      (0.36, 0.84, 4.5),
      (0.60, 0.15, 3.0),
      (0.16, 0.44, 6.0),
      (0.69, 0.28, 5.0),
      (0.84, 0.82, 4.0),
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
                    color: const Color(0xFFFF8CF3).withValues(alpha: 0.85),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6EA8FF).withValues(alpha: 0.5),
                        blurRadius: 14,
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

class _PageData {
  const _PageData({
    required this.title,
    required this.description,
    required this.cardStart,
    required this.cardEnd,
    required this.borderGlow,
    required this.accent,
    required this.buttonColors,
    required this.artwork,
  });

  final String title;
  final String description;
  final Color cardStart;
  final Color cardEnd;
  final Color borderGlow;
  final Color accent;
  final List<Color> buttonColors;
  final _ArtworkKind artwork;
}

enum _ArtworkKind {
  welcome,
  track,
  support,
}
