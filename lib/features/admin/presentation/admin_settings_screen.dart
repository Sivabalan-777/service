import 'package:flutter/material.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _urgentAlerts = true;
  bool _dailySummary = true;
  bool _multiBranchMode = false;
  bool _roleRestrictions = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AdminSettingsBackground(),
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
                    'Admin Settings',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  const _AdminProfileCard(),
                  const SizedBox(height: 16),
                  _AdminToggleCard(
                    title: 'Urgent Alerts',
                    subtitle: 'Receive immediate alerts for high-priority tickets and delayed jobs.',
                    value: _urgentAlerts,
                    onChanged: (value) {
                      setState(() {
                        _urgentAlerts = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _AdminToggleCard(
                    title: 'Daily Summary',
                    subtitle: 'Get a daily operations summary with revenue and ticket updates.',
                    value: _dailySummary,
                    onChanged: (value) {
                      setState(() {
                        _dailySummary = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _AdminToggleCard(
                    title: 'Multi-Branch Mode',
                    subtitle: 'Prepare the admin UI for multiple service locations.',
                    value: _multiBranchMode,
                    onChanged: (value) {
                      setState(() {
                        _multiBranchMode = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _AdminToggleCard(
                    title: 'Role Restrictions',
                    subtitle: 'Keep action visibility scoped to role and permission settings.',
                    value: _roleRestrictions,
                    onChanged: (value) {
                      setState(() {
                        _roleRestrictions = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const _AdminPermissionsCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminProfileCard extends StatelessWidget {
  const _AdminProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Admin Profile',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 12),
          Text('Name: Service Operations Lead', style: TextStyle(color: Color(0xFFD5DAFF))),
          SizedBox(height: 6),
          Text('Email: admin@gmail.com', style: TextStyle(color: Color(0xFFD5DAFF))),
          SizedBox(height: 6),
          Text('Branch: Chennai Central', style: TextStyle(color: Color(0xFFD5DAFF))),
        ],
      ),
    );
  }
}

class _AdminToggleCard extends StatelessWidget {
  const _AdminToggleCard({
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
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), height: 1.35)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFFFF85C0),
          ),
        ],
      ),
    );
  }
}

class _AdminPermissionsCard extends StatelessWidget {
  const _AdminPermissionsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Permissions',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 12),
          Text('Operations Control: Enabled', style: TextStyle(color: Color(0xFFD5DAFF))),
          SizedBox(height: 6),
          Text('Revenue Analytics: Enabled', style: TextStyle(color: Color(0xFFD5DAFF))),
          SizedBox(height: 6),
          Text('Branch Configuration: Placeholder UI ready', style: TextStyle(color: Color(0xFFD5DAFF))),
        ],
      ),
    );
  }
}

class _AdminSettingsBackground extends StatelessWidget {
  const _AdminSettingsBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.85, -0.95),
          radius: 1.45,
          colors: [Color(0xFF2A0D22), Color(0xFF09061A)],
        ),
      ),
    );
  }
}
