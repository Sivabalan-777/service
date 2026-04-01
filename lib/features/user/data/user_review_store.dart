import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserReview {
  const UserReview({
    required this.bookingId,
    required this.device,
    required this.rating,
    required this.comment,
    required this.createdAtLabel,
  });

  final String bookingId;
  final String device;
  final int rating;
  final String comment;
  final String createdAtLabel;

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'device': device,
      'rating': rating,
      'comment': comment,
      'createdAtLabel': createdAtLabel,
    };
  }

  factory UserReview.fromJson(Map<String, dynamic> json) {
    return UserReview(
      bookingId: json['bookingId'] as String,
      device: json['device'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String,
      createdAtLabel: json['createdAtLabel'] as String,
    );
  }
}

class UserReviewStore extends ChangeNotifier {
  UserReviewStore._();

  static final UserReviewStore instance = UserReviewStore._();
  static const _storageKey = 'user_review_store';

  final List<UserReview> _reviews = [
    const UserReview(
      bookingId: '#MS-2040',
      device: 'OnePlus 11',
      rating: 5,
      comment: 'Battery replacement was quick and the pickup updates were clear.',
      createdAtLabel: '2 days ago',
    ),
  ];

  List<UserReview> get reviews => List.unmodifiable(_reviews);

  UserReview? reviewForBooking(String bookingId) {
    try {
      return _reviews.firstWhere((review) => review.bookingId == bookingId);
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _reviews
      ..clear()
      ..addAll(
        decoded.map((item) => UserReview.fromJson(item as Map<String, dynamic>)),
      );
    notifyListeners();
  }

  Future<void> saveReview({
    required String bookingId,
    required String device,
    required int rating,
    required String comment,
  }) async {
    final existingIndex = _reviews.indexWhere((review) => review.bookingId == bookingId);
    final review = UserReview(
      bookingId: bookingId,
      device: device,
      rating: rating,
      comment: comment,
      createdAtLabel: 'Just now',
    );

    if (existingIndex == -1) {
      _reviews.insert(0, review);
    } else {
      _reviews[existingIndex] = review;
    }
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_reviews.map((review) => review.toJson()).toList()),
    );
  }
}
