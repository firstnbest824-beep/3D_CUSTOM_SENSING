import 'package:dio/dio.dart';
import '../../domain/entities/user.dart';

class AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSource(this._dio);

  Future<User> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return User.fromMap(response.data);
    } on DioError catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Login failed');
    }
  }

  Future<User> signup(String email, String name, String password, String tenantId) async {
    try {
      final response = await _dio.post(
        '/auth/signup',
        data: {
          'email': email,
          'name': name,
          'password': password,
          'tenantId': tenantId,
        },
      );
      return User.fromMap(response.data);
    } on DioError catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Signup failed');
    }
  }

  Future<String> refreshToken(String token) async {
    try {
      final response = await _dio.post(
        '/auth/refresh-token',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['token'];
    } on DioError catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Token refresh failed');
    }
  }

  Future<void> logout(String token) async {
    try {
      await _dio.post(
        '/auth/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioError catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Logout failed');
    }
  }
}