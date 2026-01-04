import 'package:dio/dio.dart';
import 'api_client.dart';

class AuthService {
  final _api = ApiClient.instance;

  /// ВАЖНО: поля username/password могут отличаться.
  /// Когда скинешь AuthController.php — подгоним 1:1.
  Future<String> login({
    required String username,
    required String password,
  }) async {
    final res = await _api.dio.post(
      '/auth/token',
      data: {'username': username, 'password': password},
    );

    final data = res.data;
    final token =
        (data is Map && data['token'] is String) ? data['token'] as String : null;

    if (token == null || token.isEmpty) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: 'Token not found in response',
      );
    }

    await _api.saveToken(token);
    return token;
  }

  Future<void> register({
    required String username,
    required String password,
  }) async {
    await _api.dio.post(
      '/users/register',
      data: {'username': username, 'password': password},
    );
  }

  Future<void> logout() => _api.clearToken();
}
