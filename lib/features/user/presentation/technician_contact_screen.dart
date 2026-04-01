import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';

class TechnicianContactScreen extends StatelessWidget {
  const TechnicianContactScreen({
    super.key,
    required this.booking,
  });

  final UserBooking booking;

  @override
  Widget build(BuildContext context) {
    final hasTechnician = booking.technician != 'Awaiting assignment';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _TechnicianContactBackground(),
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
                    'Technician Contact',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [Color(0xFF2697FF), Color(0xFFB92DFF)]),
                          ),
                          child: const Icon(Icons.engineering_rounded, color: Colors.white, size: 42),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          booking.technician,
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hasTechnician
                              ? 'Certified mobile repair specialist with live status updates.'
                              : 'Technician will be assigned shortly after the booking is confirmed.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _ContactInfoCard(
                    title: 'Phone',
                    value: '+91 98765 44000',
                    icon: Icons.call_rounded,
                  ),
                  const SizedBox(height: 12),
                  const _ContactInfoCard(
                    title: 'ETA',
                    value: 'Arrival in 25 minutes',
                    icon: Icons.schedule_rounded,
                  ),
                  const SizedBox(height: 12),
                  const _ContactInfoCard(
                    title: 'Service Zone',
                    value: 'Chennai City Service Route 3',
                    icon: Icons.location_on_rounded,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: hasTechnician ? () {} : null,
                          icon: const Icon(Icons.call_rounded),
                          label: const Text('Call'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: hasTechnician ? () {} : null,
                          icon: const Icon(Icons.chat_bubble_rounded),
                          label: const Text('Message'),
                        ),
                      ),
                    ],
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

class _ContactInfoCard extends StatelessWidget {
  const _ContactInfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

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
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: const Color(0xFF76F4FF).withValues(alpha: 0.12),
            ),
            child: Icon(icon, color: const Color(0xFF76F4FF)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 13)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TechnicianContactBackground extends StatelessWidget {
  const _TechnicianContactBackground();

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
