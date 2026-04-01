import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';

class AdminBookingDetailScreen extends StatefulWidget {
  const AdminBookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  @override
  State<AdminBookingDetailScreen> createState() => _AdminBookingDetailScreenState();
}

class _AdminBookingDetailScreenState extends State<AdminBookingDetailScreen> {
  final TextEditingController _adminNoteController = TextEditingController();
  final TextEditingController _estimateController = TextEditingController();
  static const List<String> _technicians = [
    'Rahul Sharma',
    'Anita Verma',
    'Vikram Joshi',
    'Meera Nair',
  ];

  Future<void> _updateStatus(UserBooking booking, String status) async {
    await UserBookingStore.instance.updateBookingStatus(
      booking.id,
      status,
      latestUpdate: 'Admin updated booking to $status.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Booking Status Updated',
      message: '${booking.id} moved to $status by the service team.',
      category: 'Service',
      targetType: 'booking',
      targetId: booking.id,
    );
  }

  Future<void> _assignTechnician(UserBooking booking, String technician) async {
    await UserBookingStore.instance.assignTechnician(
      booking.id,
      technician,
      latestUpdate: 'Technician $technician assigned by admin.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Technician Assigned',
      message: '$technician has been assigned to ${booking.id}.',
      category: 'Service',
      targetType: 'tracking',
      targetId: booking.id,
    );
  }

  Future<void> _acceptOrder(UserBooking booking) async {
    await UserBookingStore.instance.acceptOrder(
      booking.id,
      latestUpdate: 'Admin accepted the booking and started estimate review.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Order Accepted',
      message: '${booking.id} was accepted by admin. Estimate review is underway.',
      category: 'Booking',
      targetType: 'booking',
      targetId: booking.id,
    );
  }

  Future<void> _rejectOrder(UserBooking booking) async {
    await UserBookingStore.instance.rejectOrder(
      booking.id,
      latestUpdate: 'Admin rejected the booking after reviewing the request.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Order Rejected',
      message: '${booking.id} was rejected by admin. Please contact support for more details.',
      category: 'Booking',
      targetType: 'booking',
      targetId: booking.id,
    );
  }

  Future<void> _sendEstimate(UserBooking booking) async {
    final rawAmount = _estimateController.text.trim();
    if (rawAmount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the estimate amount before sending it.')),
      );
      return;
    }

    final normalizedAmount = rawAmount.toLowerCase().startsWith('rs') ? rawAmount : 'Rs $rawAmount';
    try {
      await UserBookingStore.instance.sendEstimate(
        booking.id,
        normalizedAmount,
        latestUpdate: 'Admin shared an estimate and is waiting for customer approval.',
      );
      await UserNotificationStore.instance.addNotification(
        title: 'Estimate Sent',
        message: 'Admin shared an estimate of $normalizedAmount for ${booking.id}.',
        category: 'Booking',
        targetType: 'booking',
        targetId: booking.id,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Estimate sent to the user for ${booking.id}.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Send estimate failed: $e')),
      );
    }
  }

  Future<void> _showAdminRescheduleDialog(UserBooking booking) async {
    var selectedDate = 'Tomorrow';
    var selectedTime = '2 PM';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF17122F),
              title: const Text(
                'Admin Reschedule',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select day', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Today', 'Tomorrow', 'Friday'].map((date) {
                      final isSelected = date == selectedDate;
                      return ChoiceChip(
                        label: Text(date),
                        selected: isSelected,
                        onSelected: (_) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select time', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['10 AM', '2 PM', '6 PM'].map((time) {
                      final isSelected = time == selectedTime;
                      return ChoiceChip(
                        label: Text(time),
                        selected: isSelected,
                        onSelected: (_) {
                          setDialogState(() {
                            selectedTime = time;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final newSlot = '$selectedDate, $selectedTime';
                    await UserBookingStore.instance.rescheduleBooking(booking.id, newSlot);
                    await UserNotificationStore.instance.addNotification(
                      title: 'Admin Rescheduled Booking',
                      message: '${booking.id} was rescheduled to $newSlot.',
                      category: 'Booking',
                      targetType: 'booking',
                      targetId: booking.id,
                    );
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _adminNoteController.dispose();
    _estimateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserBookingStore.instance,
      builder: (context, _) {
        final booking = UserBookingStore.instance.bookingById(widget.bookingId);
        if (booking == null) {
          return const Scaffold(body: Center(child: Text('Booking not found')));
        }
        if (_estimateController.text.isEmpty && booking.amount != 'Pending admin estimate') {
          _estimateController.text = booking.amount.replaceFirst('Rs ', '');
        }
        final canAssignTechnician = booking.isEstimateApprovedByUser && booking.status != 'Rejected';

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _AdminDetailBackground(),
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
                        'Booking Control',
                        style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      _AdminInfoCard(title: 'Booking ID', value: booking.id),
                      const SizedBox(height: 12),
                      _AdminInfoCard(title: 'Customer Device', value: booking.device),
                      const SizedBox(height: 12),
                      _AdminInfoCard(title: 'Issue', value: booking.issue),
                      const SizedBox(height: 12),
                      _AdminInfoCard(title: 'Estimate', value: booking.amount),
                      const SizedBox(height: 12),
                      _AdminInfoCard(title: 'Current Technician', value: booking.technician),
                      const SizedBox(height: 12),
                      _AdminInfoCard(title: 'Latest Update', value: booking.latestUpdate),
                      const SizedBox(height: 18),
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
                              'Order Decision',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    onPressed: booking.status == 'Rejected' ? null : () => _acceptOrder(booking),
                                    child: const Text('Order Accepted'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _rejectOrder(booking),
                                    child: const Text('Order Rejected'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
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
                              'Send Estimate',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _estimateController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Enter estimate amount',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                                prefixText: 'Rs ',
                                prefixStyle: const TextStyle(color: Color(0xFF76F4FF)),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.04),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: booking.status == 'Rejected' ? null : () => _sendEstimate(booking),
                              child: const Text('Send Estimate To User'),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              booking.isEstimateApprovedByUser
                                  ? 'User approved the estimate. Technician assignment is unlocked.'
                                  : 'Technician assignment will unlock after the user approves the estimate.',
                              style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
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
                              'Assign Technician',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            if (!canAssignTechnician) ...[
                              const Text(
                                'Waiting for customer estimate approval before a technician can be assigned.',
                                style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                              ),
                              const SizedBox(height: 14),
                            ],
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: _technicians.map((technician) {
                                final isSelected = technician == booking.technician;
                                return ChoiceChip(
                                  label: Text(technician),
                                  selected: isSelected,
                                  onSelected: canAssignTechnician ? (_) => _assignTechnician(booking, technician) : null,
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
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
                              'Update Status',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: const ['Booked', 'Repairing', 'Ready', 'Completed', 'Cancelled'].map((status) {
                                return status;
                              }).map((status) {
                                final isSelected = status == booking.status;
                                return ChoiceChip(
                                  label: Text(status),
                                  selected: isSelected,
                                  onSelected: (_) {
                                    _updateStatus(booking, status);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                _showAdminRescheduleDialog(booking);
                              },
                              child: const Text('Reschedule'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Admin change note saved locally')),
                                );
                              },
                              child: const Text('Save Note'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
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
                              'Internal Service Notes',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _adminNoteController,
                              maxLines: 4,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Add technician instructions, customer context, or internal notes...',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.04),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide.none,
                                ),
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
      },
    );
  }
}

class _AdminInfoCard extends StatelessWidget {
  const _AdminInfoCard({
    required this.title,
    required this.value,
  });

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

class _AdminDetailBackground extends StatelessWidget {
  const _AdminDetailBackground();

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
