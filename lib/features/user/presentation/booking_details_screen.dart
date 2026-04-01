import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/data/user_profile_store.dart';
import 'package:service/features/user/data/user_review_store.dart';
import 'package:service/features/user/presentation/invoice_screen.dart';
import 'package:service/features/user/presentation/payment_screen.dart';
import 'package:service/features/user/presentation/review_screen.dart';
import 'package:service/features/user/presentation/technician_contact_screen.dart';
import 'package:service/features/user/presentation/tracking_screen.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({
    super.key,
    required this.booking,
  });

  final UserBooking booking;

  Future<void> _showRescheduleDialog(BuildContext context, UserBooking booking) async {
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
                'Reschedule Booking',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pick a day', style: TextStyle(color: Colors.white70)),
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
                  const Text('Pick a time', style: TextStyle(color: Colors.white70)),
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
                      title: 'Booking Rescheduled',
                      message: '${booking.id} was moved to $newSlot.',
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

  Future<void> _rebookService(BuildContext context, UserBooking booking) async {
    final rebooked = UserBooking(
      id: '#MS-${2050 + UserBookingStore.instance.bookings.length}',
      device: booking.device,
      issue: booking.issue,
      serviceMode: booking.serviceMode,
      slot: 'Tomorrow, 10 AM',
      description: 'Rebooked from ${booking.id}',
      amount: booking.amount,
      status: 'Booked',
      address: booking.serviceMode == 'Walk-in'
          ? 'Service Center Walk-in'
          : (UserProfileStore.instance.defaultAddress?.address ?? booking.address),
      technician: 'Awaiting assignment',
      latestUpdate: 'Rebooked from previous service.',
    );

    await UserBookingStore.instance.addBooking(rebooked);
    await UserNotificationStore.instance.addNotification(
      title: 'Rebook Created',
      message: 'A new booking ${rebooked.id} was created from ${booking.id}.',
      category: 'Booking',
      targetType: 'booking',
      targetId: rebooked.id,
    );
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingDetailsScreen(booking: rebooked),
      ),
    );
  }

  Future<void> _approveEstimate(BuildContext context, UserBooking booking) async {
    await UserBookingStore.instance.approveEstimate(
      booking.id,
      latestUpdate: 'Customer approved the estimate. Admin can now assign a technician.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Estimate Approved',
      message: 'You approved the estimate for ${booking.id}. Technician assignment will follow shortly.',
      category: 'Booking',
      targetType: 'booking',
      targetId: booking.id,
    );
  }

  Future<void> _rejectEstimate(BuildContext context, UserBooking booking) async {
    await UserBookingStore.instance.rejectEstimate(
      booking.id,
      latestUpdate: 'Customer requested a revised estimate from admin.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Estimate Rejected',
      message: 'You requested a revised estimate for ${booking.id}.',
      category: 'Booking',
      targetType: 'booking',
      targetId: booking.id,
    );
  }

  Future<bool> _confirmCancellation(BuildContext context, UserBooking booking) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF17122F),
          title: const Text(
            'Cancel Booking?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          content: Text(
            'This will cancel ${booking.id} for ${booking.device}. You can still rebook the service later.',
            style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep Booking'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Cancel Service'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        UserBookingStore.instance,
        UserReviewStore.instance,
      ]),
      builder: (context, _) {
        final latestBooking = UserBookingStore.instance.bookingById(booking.id) ?? booking;
        final existingReview = UserReviewStore.instance.reviewForBooking(latestBooking.id);
        final estimatePending = latestBooking.amount == 'Pending admin estimate';
        final canApproveEstimate = latestBooking.status == 'Estimate Sent' && !latestBooking.isEstimateApprovedByUser;
        final canPay = !latestBooking.isPaid && !estimatePending && latestBooking.isEstimateApprovedByUser;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _DetailsBackground(),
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
                        'Booking Details',
                        style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      _DetailCard(title: 'Order ID', value: latestBooking.id),
                      if (latestBooking.customerName.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _DetailCard(title: 'Customer Name', value: latestBooking.customerName),
                      ],
                      const SizedBox(height: 14),
                      _DetailCard(title: 'Device', value: latestBooking.device),
                      if (latestBooking.mobileModel.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _DetailCard(title: 'Mobile Model', value: latestBooking.mobileModel),
                      ],
                      const SizedBox(height: 14),
                      _DetailCard(title: 'Issue', value: latestBooking.issue),
                      const SizedBox(height: 14),
                      _DetailCard(title: 'Service Mode', value: latestBooking.serviceMode),
                      const SizedBox(height: 14),
                      _DetailCard(title: 'Pickup Slot', value: latestBooking.slot),
                      const SizedBox(height: 14),
                      _DetailCard(title: 'Address', value: latestBooking.address),
                      const SizedBox(height: 14),
                      _DetailCard(title: 'Estimated Amount', value: latestBooking.amount),
                      if (estimatePending) ...[
                        const SizedBox(height: 14),
                        const _DetailCard(
                          title: 'Estimate Status',
                          value: 'Admin will review the issue, photos, and service mode before sharing the final cost.',
                        ),
                      ],
                      if (canApproveEstimate) ...[
                        const SizedBox(height: 14),
                        const _DetailCard(
                          title: 'Action Required',
                          value: 'Review the estimate below. Once you approve it, the admin can assign a technician.',
                        ),
                      ],
                      const SizedBox(height: 14),
                      _DetailCard(title: 'Payment Status', value: latestBooking.isPaid ? 'Paid' : 'Pending'),
                      if (latestBooking.imagePaths.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _DetailCard(title: 'Uploaded Images', value: '${latestBooking.imagePaths.length} selected from gallery'),
                      ],
                      const SizedBox(height: 14),
                      _TechnicianCard(booking: latestBooking),
                      const SizedBox(height: 14),
                      const _ServiceChecklistCard(),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(colors: [Color(0xFF2697FF), Color(0xFFB92DFF)]),
                          ),
                          child: FilledButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TrackingScreen(booking: latestBooking),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                            ),
                            child: const Text(
                              'Track Booking',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                      if (canApproveEstimate) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: () async {
                                  await _approveEstimate(context, latestBooking);
                                },
                                child: const Text('Approve Estimate'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await _rejectEstimate(context, latestBooking);
                                },
                                child: const Text('Reject Estimate'),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (canPay) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton(
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PaymentScreen(booking: latestBooking),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: const Color(0xFF76F4FF).withValues(alpha: 0.45)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            child: const Text(
                              'Complete Payment',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                      if (!latestBooking.isEstimateApprovedByUser && !estimatePending && !latestBooking.isPaid) ...[
                        const SizedBox(height: 12),
                        const _DetailCard(
                          title: 'Payment Locked',
                          value: 'Payment will open after you approve the admin estimate.',
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => InvoiceScreen(booking: latestBooking),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: const Color(0xFFB14EFF).withValues(alpha: 0.45)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: const Text(
                            'View Invoice',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: latestBooking.status == 'Cancelled'
                                  ? null
                                  : () async {
                                      final confirmed = await _confirmCancellation(context, latestBooking);
                                      if (!confirmed) return;
                                      await UserBookingStore.instance.cancelBooking(latestBooking.id);
                                      await UserNotificationStore.instance.addNotification(
                                        title: 'Booking Cancelled',
                                        message: '${latestBooking.id} was cancelled successfully.',
                                        category: 'Booking',
                                        targetType: 'booking',
                                        targetId: latestBooking.id,
                                      );
                                      if (context.mounted) {
                                        Navigator.of(context).maybePop();
                                      }
                                    },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: const Color(0xFFFF7BC0).withValues(alpha: 0.45)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                _showRescheduleDialog(context, latestBooking);
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: const Color(0xFF76F4FF).withValues(alpha: 0.45)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text(
                                'Reschedule',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (latestBooking.status == 'Completed') ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton(
                            onPressed: () {
                              _rebookService(context, latestBooking);
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: const Color(0xFF76F4FF).withValues(alpha: 0.45)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            child: const Text(
                              'Rebook Service',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ReviewScreen(booking: latestBooking),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: const Color(0xFFFFC15A).withValues(alpha: 0.45)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            child: Text(
                              existingReview == null ? 'Rate Service' : 'Update Review',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        if (existingReview != null) ...[
                          const SizedBox(height: 12),
                          _DetailCard(
                            title: 'Your Review',
                            value: '${existingReview.rating}/5 stars\n${existingReview.comment}',
                          ),
                        ],
                      ],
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

class _TechnicianCard extends StatelessWidget {
  const _TechnicianCard({required this.booking});

  final UserBooking booking;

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
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [Color(0xFF2697FF), Color(0xFFB92DFF)]),
            ),
            child: const Icon(Icons.engineering_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.technician,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.technician == 'Awaiting assignment'
                      ? 'Technician will be assigned after confirmation.'
                      : 'Certified mobile repair specialist assigned to your service.',
                  style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                ),
                if (booking.technician != 'Awaiting assignment') ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Experience: 6+ years | Rating: 4.9',
                    style: TextStyle(color: Color(0xFF76F4FF), fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
          if (booking.technician != 'Awaiting assignment')
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TechnicianContactScreen(booking: booking),
                  ),
                );
              },
              child: const Text('Contact'),
            ),
        ],
      ),
    );
  }
}

class _ServiceChecklistCard extends StatelessWidget {
  const _ServiceChecklistCard();

  @override
  Widget build(BuildContext context) {
    const items = [
      'Initial device inspection completed',
      'Issue diagnosis recorded',
      'Spare part availability confirmed',
    ];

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
            'Service Checklist',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: Color(0xFF7CFFCE), size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(color: Color(0xFFD5DAFF)),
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

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.value});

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

class _DetailsBackground extends StatelessWidget {
  const _DetailsBackground();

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
