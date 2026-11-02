
import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthApi {
  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.dio.post(
      '/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final result = Map<String, dynamic>.from(response.data);

    if (result['success'] == true) {
      final data = Map<String, dynamic>.from(result['data']);
      final token = data['token'] as String;

      await TokenStorage.saveToken(token);
    }

    return result;
  }

  // MENGAMBIL DATA USER
  static Future<Map<String, dynamic>> getUser() async {
    final token = await TokenStorage.getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final response = await ApiClient.dio.get(
      '/user',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    return Map<String, dynamic>.from(response.data);
  }

  // LOGOUT
  static Future<void> logout() async {
    final token = await TokenStorage.getToken();

    if (token != null) {
      await ApiClient.dio.post(
        '/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    }

    await TokenStorage.deleteToken();
  }
}
