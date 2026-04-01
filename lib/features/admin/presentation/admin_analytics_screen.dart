import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_support_store.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = UserBookingStore.instance.bookings;
    final completed = bookings.where((item) => item.status == 'Completed').length;
    final active = bookings.where((item) => item.status == 'Repairing' || item.status == 'Booked').length;
    final cancelled = bookings.where((item) => item.status == 'Cancelled').length;
    final tickets = UserSupportStore.instance.tickets.length;
    final revenue = bookings.where((item) => item.isPaid).fold<int>(0, (sum, item) => sum + _parseAdminAmount(item.amount));

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AdminAnalyticsBackground(),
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
                    'Admin Analytics',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Snapshot cards for service flow, revenue, ticket pressure, and completion trends.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.74), height: 1.35),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _AnalyticsCard(
                          title: 'Revenue',
                          value: 'Rs $revenue',
                          accent: const Color(0xFFFFC15A),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AnalyticsCard(
                          title: 'Tickets',
                          value: '$tickets',
                          accent: const Color(0xFFFF85C0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _AnalyticsCard(
                          title: 'Active Jobs',
                          value: '$active',
                          accent: const Color(0xFF77F3FF),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AnalyticsCard(
                          title: 'Completed',
                          value: '$completed',
                          accent: const Color(0xFF8AFFBF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Service Distribution',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        _MetricBar(label: 'Completed', value: completed, total: bookings.length, color: const Color(0xFF8AFFBF)),
                        const SizedBox(height: 12),
                        _MetricBar(label: 'Active', value: active, total: bookings.length, color: const Color(0xFF77F3FF)),
                        const SizedBox(height: 12),
                        _MetricBar(label: 'Cancelled', value: cancelled, total: bookings.length, color: const Color(0xFFFF9DBA)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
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
                          'Operational Insights',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 12),
                        Text('Top Service Type: Screen repair', style: TextStyle(color: Color(0xFFD5DAFF))),
                        SizedBox(height: 8),
                        Text('Best Technician Utilization: Rahul Sharma', style: TextStyle(color: Color(0xFFD5DAFF))),
                        SizedBox(height: 8),
                        Text('Support Trend: Ticket volume stable this week', style: TextStyle(color: Color(0xFFD5DAFF))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.title,
    required this.value,
    required this.accent,
  });

  final String title;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.white.withValues(alpha: 0.72))),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _MetricBar extends StatelessWidget {
  const _MetricBar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
  });

  final String label;
  final int value;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : value / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _AdminAnalyticsBackground extends StatelessWidget {
  const _AdminAnalyticsBackground();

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

int _parseAdminAmount(String amount) {
  final digits = amount.replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(digits) ?? 0;
}
