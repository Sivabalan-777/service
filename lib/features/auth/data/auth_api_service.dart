import 'package:service/core/network/api_client.dart';

class AuthApiService {
  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final result = await ApiClient.instance.post(
      '/auth/signup',
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      },
    );

    return result['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await ApiClient.instance.post(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );

    return result['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    final result = await ApiClient.instance.post(
      '/auth/forgot-password',
      body: {
        'email': email,
      },
    );

    return result;
  }
}
