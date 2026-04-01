import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:service/features/user/data/user_booking_api_service.dart';
import 'package:service/features/user/data/user_profile_store.dart';

class UserBooking {
  const UserBooking({
    required this.id,
    required this.device,
    required this.issue,
    required this.serviceMode,
    required this.slot,
    required this.description,
    required this.amount,
    required this.status,
    required this.address,
    required this.technician,
    required this.latestUpdate,
    this.customerName = '',
    this.mobileModel = '',
    this.imagePaths = const [],
    this.isOrderAcceptedByAdmin = false,
    this.isEstimateApprovedByUser = false,
    this.isPaid = false,
  });

  final String id;
  final String device;
  final String issue;
  final String serviceMode;
  final String slot;
  final String description;
  final String amount;
  final String status;
  final String address;
  final String technician;
  final String latestUpdate;
  final String customerName;
  final String mobileModel;
  final List<String> imagePaths;
  final bool isOrderAcceptedByAdmin;
  final bool isEstimateApprovedByUser;
  final bool isPaid;

  UserBooking copyWith({
    String? id,
    String? device,
    String? issue,
    String? serviceMode,
    String? slot,
    String? description,
    String? amount,
    String? status,
    String? address,
    String? technician,
    String? latestUpdate,
    String? customerName,
    String? mobileModel,
    List<String>? imagePaths,
    bool? isOrderAcceptedByAdmin,
    bool? isEstimateApprovedByUser,
    bool? isPaid,
  }) {
    return UserBooking(
      id: id ?? this.id,
      device: device ?? this.device,
      issue: issue ?? this.issue,
      serviceMode: serviceMode ?? this.serviceMode,
      slot: slot ?? this.slot,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      address: address ?? this.address,
      technician: technician ?? this.technician,
      latestUpdate: latestUpdate ?? this.latestUpdate,
      customerName: customerName ?? this.customerName,
      mobileModel: mobileModel ?? this.mobileModel,
      imagePaths: imagePaths ?? this.imagePaths,
      isOrderAcceptedByAdmin:
          isOrderAcceptedByAdmin ?? this.isOrderAcceptedByAdmin,
      isEstimateApprovedByUser:
          isEstimateApprovedByUser ?? this.isEstimateApprovedByUser,
      isPaid: isPaid ?? this.isPaid,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device': device,
      'issue': issue,
      'serviceMode': serviceMode,
      'slot': slot,
      'description': description,
      'amount': amount,
      'status': status,
      'address': address,
      'technician': technician,
      'latestUpdate': latestUpdate,
      'customerName': customerName,
      'mobileModel': mobileModel,
      'imagePaths': imagePaths,
      'isOrderAcceptedByAdmin': isOrderAcceptedByAdmin,
      'isEstimateApprovedByUser': isEstimateApprovedByUser,
      'isPaid': isPaid,
    };
  }

  factory UserBooking.fromJson(Map<String, dynamic> json) {
    return UserBooking(
      id: json['id'] as String,
      device: json['device'] as String,
      issue: json['issue'] as String,
      serviceMode: json['serviceMode'] as String,
      slot: json['slot'] as String,
      description: json['description'] as String,
      amount: json['amount'] as String,
      status: json['status'] as String,
      address: json['address'] as String,
      technician: json['technician'] as String,
      latestUpdate: json['latestUpdate'] as String,
      customerName: json['customerName'] as String? ?? '',
      mobileModel: json['mobileModel'] as String? ?? '',
      imagePaths:
          (json['imagePaths'] as List<dynamic>? ?? const []).cast<String>(),
      isOrderAcceptedByAdmin:
          json['isOrderAcceptedByAdmin'] as bool? ?? false,
      isEstimateApprovedByUser:
          json['isEstimateApprovedByUser'] as bool? ?? false,
      isPaid: json['isPaid'] as bool? ?? false,
    );
  }
}

class UserBookingStore extends ChangeNotifier {
  UserBookingStore._();

  static final UserBookingStore instance = UserBookingStore._();
  static const _storageKey = 'user_booking_store';

  final UserBookingApiService _apiService = UserBookingApiService();

  final List<UserBooking> _bookings = [
    const UserBooking(
      id: '#MS-2041',
      device: 'iPhone 14 Pro',
      issue: 'Screen replacement',
      serviceMode: 'Pickup',
      slot: 'March 29, 10:30 AM',
      description: 'Screen replacement in progress',
      amount: 'Rs 2,499',
      status: 'Repairing',
      address: '22 Lake View Road, Chennai',
      technician: 'Rahul Sharma',
      latestUpdate: 'Display assembly removed and replacement underway.',
      customerName: 'Alex Johnson',
      mobileModel: 'A2890',
      isPaid: true,
    ),
    const UserBooking(
      id: '#MS-2040',
      device: 'OnePlus 11',
      issue: 'Battery replacement',
      serviceMode: 'Walk-in',
      slot: 'March 20, 2:00 PM',
      description: 'Battery replacement completed',
      amount: 'Rs 1,999',
      status: 'Completed',
      address: 'Service Center Walk-in',
      technician: 'Anita Verma',
      latestUpdate: 'Battery replaced and testing completed.',
      customerName: 'Alex Johnson',
      mobileModel: 'CPH2449',
      isPaid: true,
    ),
  ];

  List<UserBooking> get bookings => List.unmodifiable(_bookings);

  UserBooking get currentRepair {
    return _bookings.firstWhere(
      (booking) =>
          booking.status == 'Repairing' ||
          booking.status == 'Booked' ||
          booking.status == 'Accepted' ||
          booking.status == 'Estimate Sent' ||
          booking.status == 'Estimate Approved' ||
          booking.status == 'Rescheduled',
      orElse: () => _bookings.first,
    );
  }

  UserBooking? bookingById(String id) {
    try {
      return _bookings.firstWhere((booking) => booking.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) return;

    final decoded = jsonDecode(raw) as List<dynamic>;
    _bookings
      ..clear()
      ..addAll(
        decoded.map(
          (item) => UserBooking.fromJson(item as Map<String, dynamic>),
        ),
      );
    notifyListeners();
  }

  Future<void> loadFromApi() async {
    final bookings = await _apiService.fetchBookings();
    _bookings
      ..clear()
      ..addAll(bookings);
    notifyListeners();
    await _save();
  }

  Future<void> addBooking(UserBooking booking) async {
    _bookings.insert(0, booking);
    notifyListeners();
    await _save();
  }

  Future<UserBooking> createBooking({
    required String device,
    required String mobileModel,
    required String issue,
    required String serviceMode,
    required String slot,
    required String description,
    required String address,
  }) async {
    final userId = UserProfileStore.instance.userId;
    final booking = await _apiService.createBooking(
      userId: userId,
      device: device,
      mobileModel: mobileModel,
      issue: issue,
      serviceMode: serviceMode,
      slot: slot,
      description: description,
      address: address,
    );

    final index = _bookings.indexWhere((item) => item.id == booking.id);
    if (index == -1) {
      _bookings.insert(0, booking);
    } else {
      _bookings[index] = booking;
    }

    notifyListeners();
    await _save();
    return booking;
  }

  Future<void> markPaid(String id) async {
    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) return;

    _bookings[index] = _bookings[index].copyWith(
      isPaid: true,
      latestUpdate:
          'Payment completed successfully. Service is ready for technician assignment.',
    );
    notifyListeners();
    await _save();
  }

  Future<void> cancelBooking(String id) async {
    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) return;

    _bookings[index] = _bookings[index].copyWith(
      status: 'Cancelled',
      latestUpdate: 'Booking cancelled by customer.',
    );
    notifyListeners();
    await _save();
  }

  Future<void> rescheduleBooking(String id, String newSlot) async {
    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) return;

    _bookings[index] = _bookings[index].copyWith(
      slot: newSlot,
      status: 'Rescheduled',
      latestUpdate: 'Pickup rescheduled to $newSlot.',
    );
    notifyListeners();
    await _save();
  }

  Future<void> updateBookingStatus(
    String id,
    String status, {
    String? latestUpdate,
  }) async {
    final updatedBooking = await _apiService.updateBookingStatus(
      id: id,
      status: status,
      latestUpdate: latestUpdate,
    );

    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _bookings.insert(0, updatedBooking);
    } else {
      _bookings[index] = updatedBooking;
    }
    notifyListeners();
    await _save();
  }

  Future<void> assignTechnician(
    String id,
    String technician, {
    String? latestUpdate,
  }) async {
    final updatedBooking = await _apiService.assignTechnician(
      id: id,
      technician: technician,
      latestUpdate: latestUpdate,
    );

    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _bookings.insert(0, updatedBooking);
    } else {
      _bookings[index] = updatedBooking;
    }
    notifyListeners();
    await _save();
  }

  Future<void> acceptOrder(String id, {String? latestUpdate}) async {
    final updatedBooking = await _apiService.acceptOrder(
      id: id,
      latestUpdate: latestUpdate,
    );

    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _bookings.insert(0, updatedBooking);
    } else {
      _bookings[index] = updatedBooking;
    }
    notifyListeners();
    await _save();
  }

  Future<void> rejectOrder(String id, {String? latestUpdate}) async {
    final updatedBooking = await _apiService.rejectOrder(
      id: id,
      latestUpdate: latestUpdate,
    );

    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _bookings.insert(0, updatedBooking);
    } else {
      _bookings[index] = updatedBooking;
    }
    notifyListeners();
    await _save();
  }

  Future<void> sendEstimate(
    String id,
    String amount, {
    String? latestUpdate,
  }) async {
    final updatedBooking = await _apiService.sendEstimate(
      id: id,
      amount: amount,
      latestUpdate: latestUpdate,
    );

    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _bookings.insert(0, updatedBooking);
    } else {
      _bookings[index] = updatedBooking;
    }
    notifyListeners();
    await _save();
  }

  Future<void> approveEstimate(String id, {String? latestUpdate}) async {
    final updatedBooking = await _apiService.approveEstimate(
      id: id,
      latestUpdate: latestUpdate,
    );

    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _bookings.insert(0, updatedBooking);
    } else {
      _bookings[index] = updatedBooking;
    }
    notifyListeners();
    await _save();
  }

  Future<void> rejectEstimate(String id, {String? latestUpdate}) async {
    final updatedBooking = await _apiService.rejectEstimate(
      id: id,
      latestUpdate: latestUpdate,
    );

    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _bookings.insert(0, updatedBooking);
    } else {
      _bookings[index] = updatedBooking;
    }
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_bookings.map((booking) => booking.toJson()).toList()),
    );
  }
}
