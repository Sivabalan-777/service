import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_profile_store.dart';
import 'package:service/features/user/presentation/booking_screen.dart';

class SavedDevicesScreen extends StatefulWidget {
  const SavedDevicesScreen({super.key});

  @override
  State<SavedDevicesScreen> createState() => _SavedDevicesScreenState();
}

class _SavedDevicesScreenState extends State<SavedDevicesScreen> {
  Future<void> _openAddDeviceDialog() async {
    final controller = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF17122F),
          title: const Text(
            'Add Device',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
          ),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Device name',
              labelStyle: TextStyle(color: Colors.white70),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await UserProfileStore.instance.addSavedDevice(controller.text);
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        UserProfileStore.instance,
        UserBookingStore.instance,
      ]),
      builder: (context, _) {
        final devices = UserProfileStore.instance.savedDevices;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _SavedDevicesBackground(),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _openAddDeviceDialog,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add Device'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Saved Devices',
                        style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Manage your trusted devices and jump into smart booking from one place.',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 14),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _TopStat(
                                label: 'Saved',
                                value: '${devices.length}',
                              ),
                            ),
                            Expanded(
                              child: _TopStat(
                                label: 'Repaired',
                                value: '${UserBookingStore.instance.bookings.where((item) => item.status == 'Completed').length}',
                              ),
                            ),
                            Expanded(
                              child: _TopStat(
                                label: 'Active',
                                value: '${UserBookingStore.instance.bookings.where((item) => item.status != 'Completed' && item.status != 'Cancelled').length}',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...devices.map(
                        (device) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _SavedDeviceCard(device: device),
                        ),
                      ),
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

class _SavedDeviceCard extends StatelessWidget {
  const _SavedDeviceCard({required this.device});

  final String device;

  @override
  Widget build(BuildContext context) {
    final relatedBookings = UserBookingStore.instance.bookings
        .where((booking) => booking.device.toLowerCase().contains(device.toLowerCase()) || device.toLowerCase().contains(booking.device.toLowerCase()))
        .toList();
    final lastIssue = relatedBookings.isNotEmpty ? relatedBookings.first.issue : _defaultIssue(device);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: const Color(0xFF6B5DFF).withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFF2697FF), Color(0xFFB92DFF)]),
                ),
                child: const Icon(Icons.phone_android_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Suggested issue: $lastIssue',
                      style: const TextStyle(color: Color(0xFFD5DAFF)),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  UserProfileStore.instance.removeSavedDevice(device);
                },
                icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF9DBA)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _DeviceChip(
                icon: Icons.build_circle_outlined,
                label: '${relatedBookings.length} service records',
              ),
              _DeviceChip(
                icon: Icons.bolt_rounded,
                label: relatedBookings.any((booking) => booking.status == 'Repairing') ? 'Repair active' : 'Ready to book',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BookingScreen(
                          initialDevice: device,
                          initialIssue: lastIssue,
                          initialDescription: 'Quick booking started for $device. Focus on $lastIssue service.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Quick Book'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BookingScreen(
                          initialDevice: device,
                          initialIssue: lastIssue,
                          initialDescription: 'Inspection request for $device with preferred issue $lastIssue.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Book with Tips'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopStat extends StatelessWidget {
  const _TopStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
        ),
      ],
    );
  }
}

class _DeviceChip extends StatelessWidget {
  const _DeviceChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withValues(alpha: 0.06),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF76F4FF)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

String _defaultIssue(String device) {
  final normalized = device.toLowerCase();
  if (normalized.contains('iphone')) {
    return 'Screen';
  }
  if (normalized.contains('oneplus')) {
    return 'Battery';
  }
  if (normalized.contains('samsung')) {
    return 'Display';
  }
  return 'Software';
}

class _SavedDevicesBackground extends StatelessWidget {
  const _SavedDevicesBackground();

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
