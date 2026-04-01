import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/data/user_support_store.dart';

class AdminAlertsScreen extends StatelessWidget {
  const AdminAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = UserNotificationStore.instance.notifications.take(6).toList();
    final openTickets = UserSupportStore.instance.tickets.where((item) => item.status == 'Open').length;
    final activeJobs = UserBookingStore.instance.bookings
        .where((item) => item.status == 'Booked' || item.status == 'Repairing' || item.status == 'Rescheduled')
        .length;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AdminAlertsBackground(),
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
                    'Admin Alerts',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _AlertSummaryCard(
                          title: 'Open Tickets',
                          value: '$openTickets',
                          accent: const Color(0xFFFF85C0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AlertSummaryCard(
                          title: 'Active Jobs',
                          value: '$activeJobs',
                          accent: const Color(0xFF77F3FF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ...notifications.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: item.isRead
                              ? Colors.white.withValues(alpha: 0.05)
                              : const Color(0xFFFF85C0).withValues(alpha: 0.10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Text(
                                  item.timeLabel,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${item.category} | ${item.message}',
                              style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                            ),
                          ],
                        ),
                      ),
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

class _AlertSummaryCard extends StatelessWidget {
  const _AlertSummaryCard({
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

class _AdminAlertsBackground extends StatelessWidget {
  const _AdminAlertsBackground();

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
