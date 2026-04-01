import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_support_store.dart';
import 'package:service/features/user/presentation/support_chat_screen.dart';
import 'package:service/features/user/presentation/support_ticket_detail_screen.dart';
import 'package:service/features/user/presentation/support_ticket_screen.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  String _selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserSupportStore.instance,
      builder: (context, _) {
        final allTickets = UserSupportStore.instance.tickets;
        final tickets = allTickets.where((ticket) {
          return _selectedStatus == 'All' || ticket.status == _selectedStatus;
        }).toList();

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _SupportBackground(),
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
                        'Support Center',
                        style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      _SupportCard(
                        title: 'Live Chat',
                        subtitle: 'Chat with our support team for instant help.',
                        icon: Icons.chat_bubble_rounded,
                        color: const Color(0xFF76F4FF),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SupportChatScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _SupportCard(
                        title: 'Raise Ticket',
                        subtitle: 'Create a support ticket for service issues.',
                        icon: Icons.confirmation_number_rounded,
                        color: const Color(0xFFFF85C0),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SupportTicketScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      const _SupportCard(
                        title: 'Call Technician',
                        subtitle: 'Get in touch with the assigned technician.',
                        icon: Icons.support_agent_rounded,
                        color: Color(0xFF7CFFCE),
                      ),
                      const SizedBox(height: 20),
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
                              'Ticket History',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ['All', 'Open', 'Closed'].map((status) {
                                final isSelected = status == _selectedStatus;
                                return ChoiceChip(
                                  label: Text(status),
                                  selected: isSelected,
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedStatus = status;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            if (tickets.isEmpty)
                              const Text(
                                'No tickets match the selected filter.',
                                style: TextStyle(color: Color(0xFFD5DAFF)),
                              ),
                            ...tickets.map(
                              (ticket) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => SupportTicketDetailScreen(ticket: ticket),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      color: Colors.white.withValues(alpha: 0.04),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${ticket.id} | ${ticket.category}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${ticket.bookingId} | ${ticket.status}',
                                          style: const TextStyle(color: Color(0xFF76F4FF), fontSize: 13),
                                        ),
                                        const SizedBox(height: 8),
                                        _PriorityChip(priority: ticket.priority),
                                        const SizedBox(height: 4),
                                        Text(
                                          ticket.message,
                                          style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () {
                                                  if (ticket.status == 'Closed') {
                                                    UserSupportStore.instance.reopenTicket(ticket.id);
                                                  } else {
                                                    UserSupportStore.instance.closeTicket(ticket.id);
                                                  }
                                                },
                                                child: Text(ticket.status == 'Closed' ? 'Reopen' : 'Close'),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: FilledButton(
                                                onPressed: () {
                                                  UserSupportStore.instance.simulateSupportReply(ticket.id);
                                                },
                                                child: const Text('Simulate Reply'),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        const Row(
                                          children: [
                                            Text(
                                              'View status timeline',
                                              style: TextStyle(
                                                color: Color(0xFFFF8CF3),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Spacer(),
                                            Icon(Icons.chevron_right_rounded, color: Colors.white54),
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
                      const SizedBox(height: 20),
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
                              'FAQ',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            ...const [
                              'How long will the repair take?',
                              'Can I reschedule pickup?',
                              'Where can I download my invoice?',
                            ].map(
                              (item) => Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: Text(item, style: TextStyle(color: Color(0xFFD5DAFF))),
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
      },
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      'High' => const Color(0xFFFF8DAE),
      'Low' => const Color(0xFF7CFFCE),
      _ => const Color(0xFFFFC15A),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.14),
      ),
      child: Text(
        '$priority Priority',
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: color.withValues(alpha: 0.16),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}

class _SupportBackground extends StatelessWidget {
  const _SupportBackground();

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
