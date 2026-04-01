import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_support_store.dart';

class AdminSupportDetailScreen extends StatefulWidget {
  const AdminSupportDetailScreen({
    super.key,
    required this.ticketId,
  });

  final String ticketId;

  @override
  State<AdminSupportDetailScreen> createState() => _AdminSupportDetailScreenState();
}

class _AdminSupportDetailScreenState extends State<AdminSupportDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  String _selectedPriority = 'Medium';

  @override
  void initState() {
    super.initState();
    final ticket = UserSupportStore.instance.ticketById(widget.ticketId);
    _selectedPriority = ticket?.priority ?? 'Medium';
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _sendReply(String ticketId) async {
    await UserSupportStore.instance.addReply(
      ticketId: ticketId,
      message: _replyController.text.trim(),
    );
    _replyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserSupportStore.instance,
      builder: (context, _) {
        final ticket = UserSupportStore.instance.ticketById(widget.ticketId);
        if (ticket == null) {
          return const Scaffold(body: Center(child: Text('Ticket not found')));
        }

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _AdminSupportBackground(),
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
                        'Support Ticket Control',
                        style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      _TicketInfo(title: 'Ticket', value: ticket.id),
                      const SizedBox(height: 12),
                      _TicketInfo(title: 'Booking', value: ticket.bookingId),
                      const SizedBox(height: 12),
                      _TicketInfo(title: 'Priority', value: ticket.priority),
                      const SizedBox(height: 12),
                      _TicketInfo(title: 'Status', value: ticket.status),
                      const SizedBox(height: 12),
                      _TicketInfo(title: 'Issue Summary', value: ticket.message),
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
                              'Priority Control',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: const ['Low', 'Medium', 'High'].map((priority) {
                                return priority;
                              }).map((priority) {
                                final isSelected = priority == _selectedPriority;
                                return ChoiceChip(
                                  label: Text(priority),
                                  selected: isSelected,
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedPriority = priority;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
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
                              child: Text(ticket.status == 'Closed' ? 'Reopen Ticket' : 'Close Ticket'),
                            ),
                          ),
                          const SizedBox(width: 12),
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
                              'Replies',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            ...ticket.replies.map(
                              (reply) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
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
                                        '${reply.author} | ${reply.timeLabel}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        reply.message,
                                        style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            TextField(
                              controller: _replyController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Write an admin reply...',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.05),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton(
                                onPressed: () {
                                  _sendReply(ticket.id);
                                },
                                child: const Text('Reply to Customer'),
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

class _TicketInfo extends StatelessWidget {
  const _TicketInfo({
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

class _AdminSupportBackground extends StatelessWidget {
  const _AdminSupportBackground();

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
