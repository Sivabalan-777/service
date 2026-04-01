import 'package:flutter/material.dart';

class AdminTechnicianDetailScreen extends StatefulWidget {
  const AdminTechnicianDetailScreen({
    super.key,
    required this.name,
    required this.specialty,
    required this.activeJobs,
    required this.availability,
  });

  final String name;
  final String specialty;
  final int activeJobs;
  final String availability;

  @override
  State<AdminTechnicianDetailScreen> createState() => _AdminTechnicianDetailScreenState();
}

class _AdminTechnicianDetailScreenState extends State<AdminTechnicianDetailScreen> {
  late String _availability;

  @override
  void initState() {
    super.initState();
    _availability = widget.availability;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _TechnicianDetailBackground(),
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
                    'Technician Detail',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  _DetailCard(title: 'Name', value: widget.name),
                  const SizedBox(height: 12),
                  _DetailCard(title: 'Specialty', value: widget.specialty),
                  const SizedBox(height: 12),
                  _DetailCard(title: 'Active Jobs', value: '${widget.activeJobs}'),
                  const SizedBox(height: 12),
                  _DetailCard(title: 'Availability', value: _availability),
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
                          'Update Availability',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: const ['Online', 'Break', 'Offline'].map((status) {
                            return status;
                          }).map((status) {
                            final isSelected = status == _availability;
                            return ChoiceChip(
                              label: Text(status),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _availability = status;
                                });
                              },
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
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Performance Notes',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Strong pickup punctuality, premium handling for display repairs, and high customer satisfaction on doorstep jobs.',
                          style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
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
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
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

class _TechnicianDetailBackground extends StatelessWidget {
  const _TechnicianDetailBackground();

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
