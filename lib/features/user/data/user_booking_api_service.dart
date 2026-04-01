import 'package:service/core/network/api_client.dart';
import 'package:service/features/user/data/user_booking_store.dart';

class UserBookingApiService {
  Future<List<UserBooking>> fetchBookings() async {
    final result = await ApiClient.instance.get('/bookings');
    final data = (result['data'] as List<dynamic>? ?? []);

    return data
        .map((item) => _mapBooking(item as Map<String, dynamic>))
        .toList();
  }

  Future<UserBooking> createBooking({
    required int? userId,
    required String device,
    required String mobileModel,
    required String issue,
    required String serviceMode,
    required String slot,
    required String description,
    required String address,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/create',
      body: {
        'user_id': userId,
        'device': device,
        'mobile_model': mobileModel,
        'issue': issue,
        'service_mode': serviceMode,
        'slot': slot,
        'description': description,
        'address': address,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  Future<UserBooking> updateBookingStatus({
    required String id,
    required String status,
    String? latestUpdate,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/update-status',
      body: {
        'id': id,
        'status': status,
        'latest_update': latestUpdate,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  Future<UserBooking> assignTechnician({
    required String id,
    required String technician,
    String? latestUpdate,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/assign-technician',
      body: {
        'id': id,
        'technician': technician,
        'latest_update': latestUpdate,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  Future<UserBooking> acceptOrder({
    required String id,
    String? latestUpdate,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/accept-order',
      body: {
        'id': id,
        'latest_update': latestUpdate,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  Future<UserBooking> rejectOrder({
    required String id,
    String? latestUpdate,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/reject-order',
      body: {
        'id': id,
        'latest_update': latestUpdate,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  Future<UserBooking> sendEstimate({
    required String id,
    required String amount,
    String? latestUpdate,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/send-estimate',
      body: {
        'id': id,
        'amount': amount,
        'latest_update': latestUpdate,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  Future<UserBooking> approveEstimate({
    required String id,
    String? latestUpdate,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/approve-estimate',
      body: {
        'id': id,
        'latest_update': latestUpdate,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  Future<UserBooking> rejectEstimate({
    required String id,
    String? latestUpdate,
  }) async {
    final result = await ApiClient.instance.post(
      '/bookings/reject-estimate',
      body: {
        'id': id,
        'latest_update': latestUpdate,
      },
    );

    return _mapBooking(result['data'] as Map<String, dynamic>);
  }

  UserBooking _mapBooking(Map<String, dynamic> json) {
    return UserBooking(
      id: json['id'] as String,
      device: json['device'] as String? ?? '',
      issue: json['issue'] as String? ?? '',
      serviceMode: json['service_mode'] as String? ?? '',
      slot: json['slot'] as String? ?? '',
      description: json['description'] as String? ?? '',
      amount: json['amount'] as String? ?? 'Rs 0',
      status: json['status'] as String? ?? '',
      address: json['address'] as String? ?? '',
      technician: json['technician'] as String? ?? '',
      latestUpdate: json['latest_update'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      mobileModel: json['mobile_model'] as String? ?? '',
      isPaid: json['is_paid'] as bool? ?? false,
      isOrderAcceptedByAdmin:
          json['is_order_accepted_by_admin'] as bool? ?? false,
      isEstimateApprovedByUser:
          json['is_estimate_approved_by_user'] as bool? ?? false,
    );
  }
}
