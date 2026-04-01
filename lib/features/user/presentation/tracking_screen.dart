import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/presentation/technician_contact_screen.dart';
import 'package:service/features/user/presentation/tracking_map_screen.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({
    super.key,
    required this.booking,
  });

  final UserBooking booking;

  @override
  Widget build(BuildContext context) {
    final timelineEntries = _buildLiveTimeline(booking);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _TrackingBackground(),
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
                    'Live Tracking',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'See where your repair is right now.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 14),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1D1A47), Color(0xFF111025)],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current Status',
                          style: TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          booking.status,
                          style: const TextStyle(
                            color: Color(0xFF76F4FF),
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _Timeline(status: booking.status),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _EtaCard(booking: booking),
                  const SizedBox(height: 14),
                  _MilestoneOverview(entries: timelineEntries),
                  const SizedBox(height: 14),
                  _InfoPanel(title: 'Technician', value: booking.technician),
                  const SizedBox(height: 14),
                  _InfoPanel(title: 'Estimated Completion', value: booking.slot),
                  const SizedBox(height: 14),
                  _InfoPanel(title: 'Latest Update', value: booking.latestUpdate),
                  const SizedBox(height: 14),
                  _TechnicianNotesCard(entries: timelineEntries),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TrackingMapScreen(booking: booking),
                          ),
                        );
                      },
                      icon: const Icon(Icons.map_rounded),
                      label: const Text('Open Interactive Map'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TechnicianContactScreen(booking: booking),
                          ),
                        );
                      },
                      icon: const Icon(Icons.support_agent_rounded),
                      label: const Text('Contact Technician'),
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

class _EtaCard extends StatelessWidget {
  const _EtaCard({required this.booking});

  final UserBooking booking;

  @override
  Widget build(BuildContext context) {
    final eta = switch (booking.status) {
      'Booked' => '60 mins',
      'Pickup Scheduled' => '40 mins',
      'Repairing' => '25 mins',
      'Ready' => '10 mins',
      'Completed' => 'Arrived',
      _ => '25 mins',
    };

    return Container(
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
            'Arrival ETA',
            style: TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            eta,
            style: TextStyle(color: Color(0xFFFFC15A), fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            booking.status == 'Completed'
                ? 'Your service cycle has been completed and the device is ready for handover.'
                : 'Technician is on the way with your replacement parts and service checklist.',
            style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _MilestoneOverview extends StatelessWidget {
  const _MilestoneOverview({required this.entries});

  final List<_LiveTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'Live Service Milestones',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: entry.isComplete
                          ? const Color(0xFF76F4FF).withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                    child: Icon(
                      entry.isComplete ? Icons.check_rounded : Icons.schedule_rounded,
                      color: entry.isComplete ? const Color(0xFF76F4FF) : const Color(0xFFD5DAFF),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.timeLabel}  ${entry.title}',
                          style: TextStyle(
                            color: entry.isComplete ? Colors.white : const Color(0xFFD5DAFF),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.detail,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.76),
                            height: 1.35,
                          ),
                        ),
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

class _TechnicianNotesCard extends StatelessWidget {
  const _TechnicianNotesCard({required this.entries});

  final List<_LiveTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final latestEntry = entries.lastWhere(
      (entry) => entry.isComplete,
      orElse: () => entries.first,
    );

    return Container(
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
            'Technician Notes',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(
            latestEntry.detail,
            style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.4),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFFB14EFF).withValues(alpha: 0.14),
            ),
            child: Text(
              'Latest milestone: ${latestEntry.title}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveTimelineEntry {
  const _LiveTimelineEntry({
    required this.title,
    required this.detail,
    required this.timeLabel,
    required this.isComplete,
  });

  final String title;
  final String detail;
  final String timeLabel;
  final bool isComplete;
}

List<_LiveTimelineEntry> _buildLiveTimeline(UserBooking booking) {
  final currentIndex = switch (booking.status) {
    'Booked' => 0,
    'Pickup Scheduled' => 1,
    'Repairing' => 2,
    'Ready' => 3,
    'Completed' => 4,
    _ => 0,
  };

  const entries = [
    (
      title: 'Booking locked in',
      detail: 'Your request has been verified and routed to the nearest mobile service desk.',
      timeLabel: '09:10 AM',
    ),
    (
      title: 'Pickup team assigned',
      detail: 'A technician has accepted the visit and packed the required inspection kit.',
      timeLabel: '10:00 AM',
    ),
    (
      title: 'Repair bench active',
      detail: 'Diagnostic checks are complete and the primary repair is now in progress.',
      timeLabel: '11:15 AM',
    ),
    (
      title: 'Quality check ready',
      detail: 'The device has cleared testing and is waiting for delivery confirmation.',
      timeLabel: '01:40 PM',
    ),
    (
      title: 'Service completed',
      detail: 'Your device has been delivered back with post-repair verification completed.',
      timeLabel: '03:05 PM',
    ),
  ];

  return List.generate(entries.length, (index) {
    final entry = entries[index];
    return _LiveTimelineEntry(
      title: entry.title,
      detail: entry.detail,
      timeLabel: entry.timeLabel,
      isComplete: index <= currentIndex,
    );
  });
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    const stages = ['Booked', 'Picked Up', 'Repairing', 'Ready', 'Delivered'];
    final currentIndex = switch (status) {
      'Booked' => 0,
      'Pickup Scheduled' => 1,
      'Repairing' => 2,
      'Ready' => 3,
      'Completed' => 4,
      _ => 0,
    };

    return Column(
      children: List.generate(stages.length, (index) {
        final isActive = index <= currentIndex;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? const Color(0xFF76F4FF) : Colors.white24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  stages[index],
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white60,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _TrackingBackground extends StatelessWidget {
  const _TrackingBackground();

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
