import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';

class TrackingMapScreen extends StatefulWidget {
  const TrackingMapScreen({
    super.key,
    required this.booking,
  });

  final UserBooking booking;

  @override
  State<TrackingMapScreen> createState() => _TrackingMapScreenState();
}

class _TrackingMapScreenState extends State<TrackingMapScreen> {
  int _selectedStopIndex = 1;
  double _routeProgress = 0.58;

  static const List<_RouteStop> _routeStops = [
    _RouteStop(
      title: 'Service Center',
      subtitle: 'Order accepted and repair kit prepared',
      color: Color(0xFF8D7CFF),
      icon: Icons.home_repair_service_rounded,
      alignment: Alignment(-0.74, 0.66),
    ),
    _RouteStop(
      title: 'Technician On Route',
      subtitle: 'Technician is moving toward your location',
      color: Color(0xFF76F4FF),
      icon: Icons.local_shipping_rounded,
      alignment: Alignment(-0.10, 0.04),
    ),
    _RouteStop(
      title: 'Customer Location',
      subtitle: 'Pickup and verification stop',
      color: Color(0xFFF6539A),
      icon: Icons.location_on_rounded,
      alignment: Alignment(0.72, -0.58),
    ),
  ];

  void _selectStop(int index) {
    setState(() {
      _selectedStopIndex = index;
      _routeProgress = switch (index) {
        0 => 0.20,
        1 => 0.58,
        _ => 0.92,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedStop = _routeStops[_selectedStopIndex];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _DemoMapBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xCC141126),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Interactive Route Map',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      color: const Color(0xE6141126),
                      border: Border.all(color: const Color(0xFF76F4FF).withValues(alpha: 0.22)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Demo Tracking Direction',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${widget.booking.technician} is assigned for ${widget.booking.id}. Tap any stop below to inspect the route stage.',
                          style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 320,
                          child: Stack(
                            children: [
                              const Positioned.fill(child: _RoutePainterLayer()),
                              ...List.generate(_routeStops.length, (index) {
                                final stop = _routeStops[index];
                                return Align(
                                  alignment: stop.alignment,
                                  child: _RouteMarker(
                                    stop: stop,
                                    isSelected: index == _selectedStopIndex,
                                    onTap: () => _selectStop(index),
                                  ),
                                );
                              }),
                              Positioned(
                                left: 16,
                                top: 16,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: const Color(0xCC141126),
                                  ),
                                  child: const Text(
                                    'Tap Markers To Explore',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Expanded(
                              child: _MapLegend(color: Color(0xFF8D7CFF), label: 'Service Center'),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: _MapLegend(color: Color(0xFF76F4FF), label: 'Technician'),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: _MapLegend(color: Color(0xFFF6539A), label: 'Customer'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _InteractiveDirectionCard(
                    stop: selectedStop,
                    progress: _routeProgress,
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
                          'Route Controller',
                          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Move the technician progress to preview different route states.',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                        ),
                        Slider(
                          value: _routeProgress,
                          onChanged: (value) {
                            setState(() {
                              _routeProgress = value;
                              if (value < 0.34) {
                                _selectedStopIndex = 0;
                              } else if (value < 0.74) {
                                _selectedStopIndex = 1;
                              } else {
                                _selectedStopIndex = 2;
                              }
                            });
                          },
                        ),
                        Text(
                          'Route progress: ${(_routeProgress * 100).round()}%',
                          style: const TextStyle(color: Color(0xFFD5DAFF)),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Turn By Turn Demo',
                          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        ..._buildDirections().map(
                          (direction) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: direction.color.withValues(alpha: 0.14),
                                  ),
                                  child: Icon(direction.icon, color: direction.color, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    direction.text,
                                    style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                                  ),
                                ),
                              ],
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
  }

  List<_DirectionStep> _buildDirections() {
    return [
      const _DirectionStep(
        text: 'Leave the service center and head north-east toward the technician hub.',
        icon: Icons.north_east_rounded,
        color: Color(0xFF8D7CFF),
      ),
      const _DirectionStep(
        text: 'Continue along the main service corridor and keep the technician route active.',
        icon: Icons.alt_route_rounded,
        color: Color(0xFF76F4FF),
      ),
      _DirectionStep(
        text: 'Final approach to customer address for ${widget.booking.serviceMode.toLowerCase()} service.',
        icon: Icons.flag_rounded,
        color: const Color(0xFFF6539A),
      ),
    ];
  }
}

class _InteractiveDirectionCard extends StatelessWidget {
  const _InteractiveDirectionCard({
    required this.stop,
    required this.progress,
  });

  final _RouteStop stop;
  final double progress;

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
            stop.title,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            stop.subtitle,
            style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(stop.color),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _InfoPill(label: 'ETA', value: '${(28 - (progress * 12)).round()} mins'),
              _InfoPill(label: 'Distance', value: '${(7.8 - (progress * 3.2)).toStringAsFixed(1)} km'),
              _InfoPill(label: 'Status', value: progress > 0.84 ? 'Arriving' : 'Moving'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withValues(alpha: 0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _DirectionStep {
  const _DirectionStep({
    required this.text,
    required this.icon,
    required this.color,
  });

  final String text;
  final IconData icon;
  final Color color;
}

class _RouteStop {
  const _RouteStop({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.alignment,
  });

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final Alignment alignment;
}

class _RouteMarker extends StatelessWidget {
  const _RouteMarker({
    required this.stop,
    required this.isSelected,
    required this.onTap,
  });

  final _RouteStop stop;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: isSelected ? 52 : 44,
            height: isSelected ? 52 : 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: stop.color,
              boxShadow: [
                BoxShadow(
                  color: stop.color.withValues(alpha: isSelected ? 0.45 : 0.28),
                  blurRadius: isSelected ? 20 : 12,
                  spreadRadius: isSelected ? 2 : 0,
                ),
              ],
            ),
            child: Icon(stop.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(
              stop.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutePainterLayer extends StatelessWidget {
  const _RoutePainterLayer();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RoutePainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0x22FFFFFF)
      ..strokeWidth = 1;

    for (double x = 20; x < size.width; x += 42) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 20; y < size.height; y += 42) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final routePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF8D7CFF), Color(0xFF76F4FF), Color(0xFFF6539A)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.16, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.30, size.height * 0.60, size.width * 0.44, size.height * 0.58)
      ..quadraticBezierTo(size.width * 0.58, size.height * 0.52, size.width * 0.70, size.height * 0.34)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.20, size.width * 0.86, size.height * 0.16);

    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapLegend extends StatelessWidget {
  const _MapLegend({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withValues(alpha: 0.06),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoMapBackground extends StatelessWidget {
  const _DemoMapBackground();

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
