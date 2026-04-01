import 'package:flutter/material.dart';

class BookingAdminChatScreen extends StatefulWidget {
  const BookingAdminChatScreen({
    super.key,
    required this.device,
    required this.issue,
  });

  final String device;
  final String issue;

  @override
  State<BookingAdminChatScreen> createState() => _BookingAdminChatScreenState();
}

class _BookingAdminChatScreenState extends State<BookingAdminChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<_BookingChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    _messages.addAll([
      _BookingChatMessage(
        author: 'Admin Desk',
        message: 'Hello, tell us a little about your ${widget.device} issue so we can prepare before booking.',
        timeLabel: 'Now',
        isMine: false,
      ),
      _BookingChatMessage(
        author: 'You',
        message: 'I need help with ${widget.issue.toLowerCase()} service and want to confirm the best slot.',
        timeLabel: 'Now',
        isMine: true,
      ),
    ]);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(
        _BookingChatMessage(
          author: 'You',
          message: text,
          timeLabel: 'Now',
          isMine: true,
        ),
      );
      _messages.add(
        _BookingChatMessage(
          author: 'Admin Desk',
          message: 'Thanks, we noted that for your booking and will prepare the right support workflow.',
          timeLabel: 'Now',
          isMine: false,
        ),
      );
    });
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _BookingChatBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Booking Admin Chat',
                              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Ask questions before confirming the booking',
                              style: TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return Align(
                        alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 320),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: message.isMine
                                ? const Color(0xFF2697FF).withValues(alpha: 0.18)
                                : Colors.white.withValues(alpha: 0.06),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.author,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                message.message,
                                style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                message.timeLabel,
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.48), fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Message admin before booking...',
                            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: _sendMessage,
                        child: const Text('Send'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingChatMessage {
  const _BookingChatMessage({
    required this.author,
    required this.message,
    required this.timeLabel,
    required this.isMine,
  });

  final String author;
  final String message;
  final String timeLabel;
  final bool isMine;
}

class _BookingChatBackground extends StatelessWidget {
  const _BookingChatBackground();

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
