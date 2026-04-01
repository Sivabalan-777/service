import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/presentation/booking_details_screen.dart';

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({
    super.key,
    required this.booking,
  });

  final UserBooking booking;

  @override
  Widget build(BuildContext context) {
    final latestBooking = UserBookingStore.instance.bookingById(booking.id) ?? booking;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _BookingSuccessBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                children: [
                  const Spacer(),
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF7CFFCE).withValues(alpha: 0.16),
                    ),
                    child: const Icon(Icons.task_alt_rounded, color: Color(0xFF7CFFCE), size: 58),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Booking Submitted',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${latestBooking.id} was sent to admin. You will get the estimate and approval updates here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => BookingDetailsScreen(booking: latestBooking),
                          ),
                        );
                      },
                      child: const Text('View Booking'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Done'),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingSuccessBackground extends StatelessWidget {
  const _BookingSuccessBackground();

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
