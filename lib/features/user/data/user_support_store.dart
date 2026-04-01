import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:service/features/user/data/user_notification_store.dart';

class SupportReply {
  const SupportReply({
    required this.author,
    required this.message,
    required this.timeLabel,
  });

  final String author;
  final String message;
  final String timeLabel;

  Map<String, dynamic> toJson() {
    return {
      'author': author,
      'message': message,
      'timeLabel': timeLabel,
    };
  }

  factory SupportReply.fromJson(Map<String, dynamic> json) {
    return SupportReply(
      author: json['author'] as String,
      message: json['message'] as String,
      timeLabel: json['timeLabel'] as String,
    );
  }
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.category,
    required this.bookingId,
    required this.message,
    required this.status,
    required this.priority,
    required this.timeline,
    this.replies = const [],
  });

  final String id;
  final String category;
  final String bookingId;
  final String message;
  final String status;
  final String priority;
  final List<String> timeline;
  final List<SupportReply> replies;

  SupportTicket copyWith({
    String? id,
    String? category,
    String? bookingId,
    String? message,
    String? status,
    String? priority,
    List<String>? timeline,
    List<SupportReply>? replies,
  }) {
    return SupportTicket(
      id: id ?? this.id,
      category: category ?? this.category,
      bookingId: bookingId ?? this.bookingId,
      message: message ?? this.message,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      timeline: timeline ?? this.timeline,
      replies: replies ?? this.replies,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'bookingId': bookingId,
      'message': message,
      'status': status,
      'priority': priority,
      'timeline': timeline,
      'replies': replies.map((reply) => reply.toJson()).toList(),
    };
  }

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] as String,
      category: json['category'] as String,
      bookingId: json['bookingId'] as String,
      message: json['message'] as String,
      status: json['status'] as String,
      priority: json['priority'] as String? ?? 'Medium',
      timeline: (json['timeline'] as List<dynamic>).cast<String>(),
      replies: (json['replies'] as List<dynamic>? ?? const [])
          .map((item) => SupportReply.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class UserSupportStore extends ChangeNotifier {
  UserSupportStore._();

  static final UserSupportStore instance = UserSupportStore._();
  static const _storageKey = 'user_support_store';

  final List<SupportTicket> _tickets = [
    const SupportTicket(
      id: 'TCK-301',
      category: 'Repair',
      bookingId: '#MS-2041',
      message: 'Need an update on technician arrival time.',
      status: 'Open',
      priority: 'High',
      timeline: [
        'Ticket created by customer',
        'Support team reviewed repair timeline',
        'Waiting for technician update',
      ],
      replies: [
        SupportReply(
          author: 'Support Team',
          message: 'We are checking with the assigned technician and will update you shortly.',
          timeLabel: '10 min ago',
        ),
      ],
    ),
  ];

  List<SupportTicket> get tickets => List.unmodifiable(_tickets);

  SupportTicket? ticketById(String id) {
    try {
      return _tickets.firstWhere((ticket) => ticket.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _tickets
      ..clear()
      ..addAll(
        decoded.map((item) => SupportTicket.fromJson(item as Map<String, dynamic>)),
      );
    notifyListeners();
  }

  Future<void> addTicket({
    required String category,
    required String bookingId,
    required String message,
  }) async {
    final ticket = SupportTicket(
      id: 'TCK-${301 + _tickets.length}',
      category: category,
      bookingId: bookingId,
      message: message,
      status: 'Open',
      priority: 'Medium',
      timeline: const [
        'Ticket created by customer',
        'Queued for support review',
        'Pending response from service team',
      ],
    );

    _tickets.insert(0, ticket);
    notifyListeners();
    await _save();
    await UserNotificationStore.instance.addNotification(
      title: 'Ticket Created',
      message: 'Support ticket ${ticket.id} has been created.',
      category: 'Support',
      targetType: 'ticket',
      targetId: ticket.id,
    );
  }

  Future<void> addReply({
    required String ticketId,
    required String message,
    String author = 'You',
  }) async {
    final index = _tickets.indexWhere((ticket) => ticket.id == ticketId);
    if (index == -1 || message.trim().isEmpty) return;

    final updatedReplies = [
      ..._tickets[index].replies,
      SupportReply(
        author: author,
        message: message.trim(),
        timeLabel: author == 'You' ? 'Just now' : 'Moments ago',
      ),
    ];
    final updatedTimeline = [
      ..._tickets[index].timeline,
      author == 'You' ? 'Customer sent a follow-up reply' : 'Support posted a new update',
    ];

    _tickets[index] = _tickets[index].copyWith(
      replies: updatedReplies,
      timeline: updatedTimeline,
    );
    notifyListeners();
    await _save();

    if (author != 'You') {
      await UserNotificationStore.instance.addNotification(
        title: 'Support Reply',
        message: 'New support reply added to ${_tickets[index].id}.',
        category: 'Support',
        targetType: 'ticket',
        targetId: _tickets[index].id,
      );
    }
  }

  Future<void> closeTicket(String ticketId) async {
    final index = _tickets.indexWhere((ticket) => ticket.id == ticketId);
    if (index == -1) return;
    _tickets[index] = _tickets[index].copyWith(
      status: 'Closed',
      timeline: [
        ..._tickets[index].timeline,
        'Ticket closed by customer',
      ],
    );
    notifyListeners();
    await _save();
  }

  Future<void> reopenTicket(String ticketId) async {
    final index = _tickets.indexWhere((ticket) => ticket.id == ticketId);
    if (index == -1) return;
    _tickets[index] = _tickets[index].copyWith(
      status: 'Open',
      timeline: [
        ..._tickets[index].timeline,
        'Ticket reopened by customer',
      ],
    );
    notifyListeners();
    await _save();
    await UserNotificationStore.instance.addNotification(
      title: 'Ticket Reopened',
      message: 'Support ticket ${_tickets[index].id} was reopened.',
      category: 'Support',
      targetType: 'ticket',
      targetId: _tickets[index].id,
    );
  }

  Future<void> simulateSupportReply(String ticketId) async {
    await addReply(
      ticketId: ticketId,
      message: 'Support checked the latest job status and confirmed the team is on it.',
      author: 'Support Team',
    );
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_tickets.map((ticket) => ticket.toJson()).toList()),
    );
  }
}
