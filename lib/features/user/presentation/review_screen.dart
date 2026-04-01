import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_review_store.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.booking,
  });

  final UserBooking booking;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _rating = 4;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final existingReview = UserReviewStore.instance.reviewForBooking(widget.booking.id);
    _rating = existingReview?.rating ?? 4;
    _controller = TextEditingController(
      text: existingReview?.comment ?? 'Service was smooth and updates were clear throughout the repair.',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existingReview = UserReviewStore.instance.reviewForBooking(widget.booking.id);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _ReviewBackground(),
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
                    'Rate Service',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.booking.device,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                  ),
                  if (existingReview != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: const Color(0xFF76F4FF).withValues(alpha: 0.14),
                      ),
                      child: Text(
                        'Previous review: ${existingReview.rating}/5',
                        style: const TextStyle(color: Color(0xFF76F4FF), fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        onPressed: () {
                          setState(() {
                            _rating = star;
                          });
                        },
                        icon: Icon(
                          star <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                          color: const Color(0xFFFFC15A),
                          size: 34,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    maxLines: 5,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Write your feedback...',
                      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF9748), Color(0xFFFF4B94)],
                        ),
                      ),
                      child: FilledButton(
                        onPressed: () {
                          UserReviewStore.instance.saveReview(
                            bookingId: widget.booking.id,
                            device: widget.booking.device,
                            rating: _rating,
                            comment: _controller.text.trim(),
                          );
                          Navigator.of(context).maybePop();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        ),
                        child: const Text(
                          'Save Review',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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

class _ReviewBackground extends StatelessWidget {
  const _ReviewBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.85, -0.95),
          radius: 1.45,
          colors: [Color(0xFF240B29), Color(0xFF09061A)],
        ),
      ),
    );
  }
}
