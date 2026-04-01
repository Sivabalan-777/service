import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_profile_store.dart';
import 'package:service/features/user/presentation/change_password_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserProfileStore.instance,
      builder: (context, _) {
        final profile = UserProfileStore.instance;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _SettingsBackground(),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Settings',
                        style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      _SettingsToggleCard(
                        title: 'Push Notifications',
                        subtitle: 'Receive booking and technician updates instantly.',
                        value: profile.pushNotifications,
                        onChanged: (value) {
                          profile.updateSettings(pushNotifications: value);
                        },
                      ),
                      const SizedBox(height: 12),
                      _SettingsToggleCard(
                        title: 'Email Updates',
                        subtitle: 'Get invoices and support responses by email.',
                        value: profile.emailUpdates,
                        onChanged: (value) {
                          profile.updateSettings(emailUpdates: value);
                        },
                      ),
                      const SizedBox(height: 12),
                      _SettingsToggleCard(
                        title: 'Dark Theme',
                        subtitle: 'Keep the neon dark interface enabled.',
                        value: profile.darkTheme,
                        onChanged: (value) {
                          profile.updateSettings(darkTheme: value);
                        },
                      ),
                      const SizedBox(height: 12),
                      _SettingsToggleCard(
                        title: 'Biometric Lock',
                        subtitle: 'Require fingerprint or face unlock before opening the app.',
                        value: profile.biometricLock,
                        onChanged: (value) {
                          profile.updateSettings(biometricLock: value);
                        },
                      ),
                      const SizedBox(height: 12),
                      _SettingsActionCard(
                        title: 'Change Password',
                        subtitle: 'Update your account password and keep your login secure.',
                        icon: Icons.lock_reset_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ChangePasswordScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      const _SettingsStatusCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsActionCard extends StatelessWidget {
  const _SettingsActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: const Color(0xFFB14EFF).withValues(alpha: 0.16),
              ),
              child: Icon(icon, color: const Color(0xFFFF8CF3)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}

class _SettingsStatusCard extends StatelessWidget {
  const _SettingsStatusCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: const Color(0xFF7CFFCE).withValues(alpha: 0.24)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded, color: Color(0xFF7CFFCE)),
              SizedBox(width: 10),
              Text(
                'Account Verified',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Your email and account details have been verified for secure service requests.',
            style: TextStyle(color: Color(0xFFD5DAFF), height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SettingsToggleCard extends StatelessWidget {
  const _SettingsToggleCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF76F4FF),
          ),
        ],
      ),
    );
  }
}

class _SettingsBackground extends StatelessWidget {
  const _SettingsBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.85, -0.95),
          radius: 1.45,
          colors: [Color(0xFF1C0E3D), Color(0xFF09061A)],
        ),
      ),
    );
  }
}
