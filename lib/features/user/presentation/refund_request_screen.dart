import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';

class RefundRequestScreen extends StatefulWidget {
  const RefundRequestScreen({
    super.key,
    required this.booking,
  });

  final UserBooking booking;

  @override
  State<RefundRequestScreen> createState() => _RefundRequestScreenState();
}

class _RefundRequestScreenState extends State<RefundRequestScreen> {
  String _reason = 'Service delayed';
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _RefundBackground(),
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
                    'Refund Request',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RefundRow(label: 'Booking', value: widget.booking.id),
                        _RefundRow(label: 'Device', value: widget.booking.device),
                        _RefundRow(label: 'Amount', value: widget.booking.amount),
                        _RefundRow(label: 'Current Status', value: widget.booking.status),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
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
                          'Select Reason',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: const [
                            'Service delayed',
                            'Issue unresolved',
                            'Wrong charge applied',
                            'Booking cancelled',
                          ].map((item) {
                            final isSelected = item == _reason;
                            return ChoiceChip(
                              label: Text(item),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _reason = item;
                                });
                              },
                              selectedColor: const Color(0xFF76F4FF),
                              labelStyle: TextStyle(
                                color: isSelected ? const Color(0xFF09061A) : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              backgroundColor: Colors.white10,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Refund Help',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'This frontend flow captures refund intent and confirmation. Backend approval and payment reversal can be connected later.',
                          style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                        ),
                      ],
                    ),
                  ),
                  if (_submitted) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFF7CFFCE).withValues(alpha: 0.12),
                      ),
                      child: const Text(
                        'Refund request submitted successfully.',
                        style: TextStyle(color: Color(0xFF7CFFCE), fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _submitted = true;
                        });
                      },
                      child: const Text('Submit Refund Request'),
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

class _RefundRow extends StatelessWidget {
  const _RefundRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _RefundBackground extends StatelessWidget {
  const _RefundBackground();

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
