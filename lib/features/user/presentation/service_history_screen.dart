import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/presentation/booking_details_screen.dart';

class ServiceHistoryScreen extends StatefulWidget {
  const ServiceHistoryScreen({super.key});

  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  String _sortOrder = 'Newest';
  String _status = 'All';

  @override
  Widget build(BuildContext context) {
    final allHistory = UserBookingStore.instance.bookings.where((booking) {
      return booking.status == 'Completed' || booking.status == 'Cancelled';
    }).toList();

    final filtered = allHistory.where((booking) {
      return _status == 'All' || booking.status == _status;
    }).toList();

    if (_sortOrder == 'Oldest') {
      filtered.sort((a, b) => a.id.compareTo(b.id));
    } else {
      filtered.sort((a, b) => b.id.compareTo(a.id));
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _ServiceHistoryBackground(),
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
                    'Service History',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Review completed and cancelled services, then reopen details or rebook when needed.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _HistoryFilterCard(
                          title: 'Sort',
                          child: DropdownButtonFormField<String>(
                            initialValue: _sortOrder,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF17122F),
                            style: const TextStyle(color: Colors.white),
                            decoration: _dropdownDecoration(),
                            items: const [
                              DropdownMenuItem(value: 'Newest', child: Text('Newest')),
                              DropdownMenuItem(value: 'Oldest', child: Text('Oldest')),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                _sortOrder = value;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HistoryFilterCard(
                          title: 'Status',
                          child: DropdownButtonFormField<String>(
                            initialValue: _status,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF17122F),
                            style: const TextStyle(color: Colors.white),
                            decoration: _dropdownDecoration(),
                            items: const [
                              DropdownMenuItem(value: 'All', child: Text('All')),
                              DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                              DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                _status = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (filtered.isEmpty)
                    const _EmptyHistoryState()
                  else
                    ...filtered.map(
                      (booking) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => BookingDetailsScreen(booking: booking),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        booking.device,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    _HistoryStatusChip(status: booking.status),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${booking.issue} | ${booking.slot}',
                                  style: const TextStyle(color: Color(0xFFD5DAFF)),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  booking.latestUpdate,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.72), height: 1.35),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      booking.amount,
                                      style: const TextStyle(
                                        color: Color(0xFF76F4FF),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      booking.id,
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.48)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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

InputDecoration _dropdownDecoration() {
  return InputDecoration(
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.05),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
  );
}

class _HistoryFilterCard extends StatelessWidget {
  const _HistoryFilterCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _HistoryStatusChip extends StatelessWidget {
  const _HistoryStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = status == 'Completed' ? const Color(0xFF7CFFCE) : const Color(0xFFFF9DBA);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.16),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: const Column(
        children: [
          Icon(Icons.history_toggle_off_rounded, size: 44, color: Color(0xFF76F4FF)),
          SizedBox(height: 14),
          Text(
            'No matching services yet',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text(
            'Completed and cancelled jobs will appear here once your service journey grows.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _ServiceHistoryBackground extends StatelessWidget {
  const _ServiceHistoryBackground();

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
