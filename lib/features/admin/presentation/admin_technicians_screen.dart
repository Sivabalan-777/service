import 'package:flutter/material.dart';
import 'package:service/features/admin/presentation/admin_technician_detail_screen.dart';

class AdminTechniciansScreen extends StatefulWidget {
  const AdminTechniciansScreen({super.key});

  @override
  State<AdminTechniciansScreen> createState() => _AdminTechniciansScreenState();
}

class _AdminTechniciansScreenState extends State<AdminTechniciansScreen> {
  final List<_TechnicianRecord> _technicians = [
    const _TechnicianRecord(
      name: 'Rahul Sharma',
      specialty: 'Pickup & Display Repair',
      activeJobs: 3,
      availability: 'Online',
      utilization: 0.78,
    ),
    const _TechnicianRecord(
      name: 'Anita Verma',
      specialty: 'Battery & Internal Diagnostics',
      activeJobs: 2,
      availability: 'Online',
      utilization: 0.62,
    ),
    const _TechnicianRecord(
      name: 'Vikram Joshi',
      specialty: 'Delivery & Quality Check',
      activeJobs: 1,
      availability: 'Break',
      utilization: 0.44,
    ),
    const _TechnicianRecord(
      name: 'Meera Nair',
      specialty: 'Software Recovery',
      activeJobs: 0,
      availability: 'Offline',
      utilization: 0.18,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AdminTechniciansBackground(),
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
                    'Technician Management',
                    style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Review workload, service specialty, and availability for your field team.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.74), height: 1.35),
                  ),
                  const SizedBox(height: 20),
                  ..._technicians.map(
                    (technician) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TechnicianAdminCard(technician: technician),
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

class _TechnicianAdminCard extends StatelessWidget {
  const _TechnicianAdminCard({required this.technician});

  final _TechnicianRecord technician;

  @override
  Widget build(BuildContext context) {
    final availabilityColor = switch (technician.availability) {
      'Online' => const Color(0xFF8AFFBF),
      'Break' => const Color(0xFFFFC15A),
      _ => const Color(0xFFFF9DBA),
    };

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
          Row(
            children: [
              Expanded(
                child: Text(
                  technician.name,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: availabilityColor.withValues(alpha: 0.14),
                ),
                child: Text(
                  technician.availability,
                  style: TextStyle(color: availabilityColor, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            technician.specialty,
            style: const TextStyle(color: Color(0xFFD5DAFF)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${technician.activeJobs} active jobs',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                ),
              ),
              const Text(
                'Utilization',
                style: TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: technician.utilization,
              minHeight: 10,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF5E8A)),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AdminTechnicianDetailScreen(
                          name: technician.name,
                          specialty: technician.specialty,
                          activeJobs: technician.activeJobs,
                          availability: technician.availability,
                        ),
                      ),
                    );
                  },
                  child: const Text('View Details'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {},
                  child: const Text('Assign Job'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TechnicianRecord {
  const _TechnicianRecord({
    required this.name,
    required this.specialty,
    required this.activeJobs,
    required this.availability,
    required this.utilization,
  });

  final String name;
  final String specialty;
  final int activeJobs;
  final String availability;
  final double utilization;
}

class _AdminTechniciansBackground extends StatelessWidget {
  const _AdminTechniciansBackground();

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
