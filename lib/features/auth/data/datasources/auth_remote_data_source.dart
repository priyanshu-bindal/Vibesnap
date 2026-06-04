import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<Map<String, dynamic>> register(String username, String email, String password);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await apiClient.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return {
        'user': UserModel.fromJson(response.data['user']),
        'access_token': response.data['access_token'],
        'refresh_token': response.data['refresh_token'],
      };
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Login failed', statusCode: e.response?.statusCode);
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> register(String username, String email, String password) async {
    try {
      final response = await apiClient.dio.post('/auth/register', data: {
        'username': username,
        'email': email,
        'password': password,
      });
      return {
        'user': UserModel.fromJson(response.data['user']),
        'access_token': response.data['access_token'],
        'refresh_token': response.data['refresh_token'],
      };
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Registration failed', statusCode: e.response?.statusCode);
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.dio.post('/auth/logout');
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Logout failed', statusCode: e.response?.statusCode);
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }
}
