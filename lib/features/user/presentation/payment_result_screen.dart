import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/presentation/invoice_screen.dart';
import 'package:service/features/user/presentation/payment_screen.dart';

class PaymentResultScreen extends StatelessWidget {
  const PaymentResultScreen({
    super.key,
    required this.booking,
    required this.methodLabel,
    required this.isSuccess,
  });

  final UserBooking booking;
  final String methodLabel;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final latestBooking = UserBookingStore.instance.bookingById(booking.id) ?? booking;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _PaymentResultBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  ),
                  const Spacer(),
                  Center(
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (isSuccess ? const Color(0xFF76F4FF) : const Color(0xFFFF8DAE)).withValues(alpha: 0.16),
                      ),
                      child: Icon(
                        isSuccess ? Icons.check_circle_rounded : Icons.error_rounded,
                        color: isSuccess ? const Color(0xFF76F4FF) : const Color(0xFFFF8DAE),
                        size: 58,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      isSuccess ? 'Payment Successful' : 'Payment Failed',
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      isSuccess
                          ? 'Paid with $methodLabel for ${latestBooking.device}.'
                          : 'Your $methodLabel payment could not be completed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 15, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (isSuccess) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => InvoiceScreen(booking: latestBooking),
                            ),
                          );
                        },
                        child: const Text('View Invoice'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Continue'),
                      ),
                    ),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<bool>(
                              builder: (_) => PaymentScreen(
                                booking: latestBooking,
                                initialMethodLabel: methodLabel,
                              ),
                            ),
                          );
                        },
                        child: const Text('Retry Payment'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Back'),
                      ),
                    ),
                  ],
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

class _PaymentResultBackground extends StatelessWidget {
  const _PaymentResultBackground();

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
