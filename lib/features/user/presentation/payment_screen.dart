import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/presentation/payment_result_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.booking,
    this.initialMethodLabel,
  });

  final UserBooking booking;
  final String? initialMethodLabel;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late String _selectedMethod;

  static const _methods = [
    ('Credit / Debit Card', Icons.credit_card_rounded),
    ('UPI / Wallet', Icons.account_balance_wallet_rounded),
    ('Cash on Delivery', Icons.payments_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _selectedMethod = widget.initialMethodLabel ?? _methods.first.$1;
  }

  Future<void> _handleSuccess() async {
    await UserBookingStore.instance.markPaid(widget.booking.id);
    await UserNotificationStore.instance.addNotification(
      title: 'Payment Success',
      message: 'Payment completed for ${widget.booking.id} using $_selectedMethod.',
      category: 'Payment',
      targetType: 'invoice',
      targetId: widget.booking.id,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => PaymentResultScreen(
          booking: widget.booking,
          methodLabel: _selectedMethod,
          isSuccess: true,
        ),
      ),
    );
  }

  Future<void> _handleFailure() async {
    await UserNotificationStore.instance.addNotification(
      title: 'Payment Failed',
      message: 'Payment attempt for ${widget.booking.id} failed on $_selectedMethod.',
      category: 'Payment',
      targetType: 'booking',
      targetId: widget.booking.id,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => PaymentResultScreen(
          booking: widget.booking,
          methodLabel: _selectedMethod,
          isSuccess: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _PaymentBackground(),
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
                    'Payment',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  _PaymentCard(booking: widget.booking),
                  const SizedBox(height: 16),
                  _MethodCard(
                    selectedMethod: _selectedMethod,
                    onChanged: (value) {
                      setState(() {
                        _selectedMethod = value;
                      });
                    },
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2697FF), Color(0xFFB92DFF)],
                        ),
                      ),
                      child: FilledButton(
                        onPressed: () {
                          _handleSuccess();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        ),
                        child: Text(
                          'Pay ${widget.booking.amount}',
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () {
                        _handleFailure();
                      },
                      child: const Text('Simulate Failure'),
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

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.booking});

  final UserBooking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            booking.device,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(booking.issue, style: const TextStyle(color: Color(0xFFD5DAFF))),
          const SizedBox(height: 18),
          const Text('Amount Due', style: TextStyle(color: Color(0xFFD5DAFF), fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            booking.amount,
            style: const TextStyle(color: Color(0xFF76F4FF), fontSize: 28, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.selectedMethod,
    required this.onChanged,
  });

  final String selectedMethod;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const methods = [
      ('Credit / Debit Card', Icons.credit_card_rounded),
      ('UPI / Wallet', Icons.account_balance_wallet_rounded),
      ('Cash on Delivery', Icons.payments_rounded),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...methods.map((method) {
            final isSelected = method.$1 == selectedMethod;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => onChanged(method.$1),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF76F4FF)
                          : const Color(0xFF4AA1FF).withValues(alpha: 0.2),
                    ),
                    color: isSelected ? const Color(0xFF76F4FF).withValues(alpha: 0.08) : null,
                  ),
                  child: Row(
                    children: [
                      Icon(method.$2, color: const Color(0xFF76F4FF)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          method.$1,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF76F4FF)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PaymentBackground extends StatelessWidget {
  const _PaymentBackground();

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
