import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserNotification {
  const UserNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.timeLabel,
    this.targetType,
    this.targetId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String category;
  final String timeLabel;
  final String? targetType;
  final String? targetId;
  final bool isRead;

  UserNotification copyWith({
    String? id,
    String? title,
    String? message,
    String? category,
    String? timeLabel,
    String? targetType,
    String? targetId,
    bool? isRead,
  }) {
    return UserNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      category: category ?? this.category,
      timeLabel: timeLabel ?? this.timeLabel,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'category': category,
      'timeLabel': timeLabel,
      'targetType': targetType,
      'targetId': targetId,
      'isRead': isRead,
    };
  }

  factory UserNotification.fromJson(Map<String, dynamic> json) {
    return UserNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      category: json['category'] as String,
      timeLabel: json['timeLabel'] as String,
      targetType: json['targetType'] as String?,
      targetId: json['targetId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

class UserNotificationStore extends ChangeNotifier {
  UserNotificationStore._();

  static final UserNotificationStore instance = UserNotificationStore._();
  static const _storageKey = 'user_notification_store';

  final List<UserNotification> _notifications = [
    const UserNotification(
      id: 'NTF-01',
      title: 'Booking Confirmed',
      message: 'Your repair request #MS-2041 has been created.',
      category: 'Booking',
      timeLabel: 'Just now',
      targetType: 'booking',
      targetId: '#MS-2041',
    ),
    const UserNotification(
      id: 'NTF-02',
      title: 'Technician Assigned',
      message: 'Rahul Sharma is assigned to your pickup.',
      category: 'Service',
      timeLabel: '12 min ago',
      targetType: 'tracking',
      targetId: '#MS-2041',
    ),
    const UserNotification(
      id: 'NTF-03',
      title: 'Payment Success',
      message: 'Your payment for screen replacement was successful.',
      category: 'Payment',
      timeLabel: '1 hr ago',
      targetType: 'invoice',
      targetId: '#MS-2041',
      isRead: true,
    ),
    const UserNotification(
      id: 'NTF-04',
      title: 'Support Ticket Updated',
      message: 'Support replied to ticket TCK-301.',
      category: 'Support',
      timeLabel: 'Yesterday',
      targetType: 'ticket',
      targetId: 'TCK-301',
      isRead: true,
    ),
  ];

  List<UserNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((item) => !item.isRead).length;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _notifications
      ..clear()
      ..addAll(
        decoded.map((item) => UserNotification.fromJson(item as Map<String, dynamic>)),
      );
    notifyListeners();
  }

  Future<void> addNotification({
    required String title,
    required String message,
    required String category,
    String? targetType,
    String? targetId,
  }) async {
    _notifications.insert(
      0,
      UserNotification(
        id: 'NTF-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        message: message,
        category: category,
        timeLabel: 'Just now',
        targetType: targetType,
        targetId: targetId,
      ),
    );
    notifyListeners();
    await _save();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
    await _save();
  }

  Future<void> markAllAsRead() async {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].isRead) continue;
      _notifications[i] = _notifications[i].copyWith(isRead: true);
      changed = true;
    }
    if (!changed) return;
    notifyListeners();
    await _save();
  }

  Future<void> deleteNotification(String id) async {
    _notifications.removeWhere((item) => item.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> clearReadNotifications() async {
    final before = _notifications.length;
    _notifications.removeWhere((item) => item.isRead);
    if (_notifications.length == before) return;
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_notifications.map((item) => item.toJson()).toList()),
    );
  }
}
