import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../app/router.dart';

class RefreshInterceptor extends Interceptor {
  final Dio dio;
  final FlutterSecureStorage secureStorage;

  RefreshInterceptor(this.dio, this.secureStorage);

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refreshToken = await secureStorage.read(key: 'refresh_token');
      if (refreshToken != null) {
        try {
          // Attempt refresh
          final response = await Dio().post(
            'https://api.vibesnap.app/v1/auth/refresh', // TODO: Use env
            data: {'refresh_token': refreshToken},
          );
          
          final newAccessToken = response.data['access_token'];
          final newRefreshToken = response.data['refresh_token'];

          await secureStorage.write(key: 'access_token', value: newAccessToken);
          await secureStorage.write(key: 'refresh_token', value: newRefreshToken);

          // Retry original request
          final opts = Options(
            method: err.requestOptions.method,
            headers: err.requestOptions.headers,
          );
          opts.headers?['Authorization'] = 'Bearer $newAccessToken';
          
          final cloneReq = await dio.request(
            err.requestOptions.path,
            options: opts,
            data: err.requestOptions.data,
            queryParameters: err.requestOptions.queryParameters,
          );

          return handler.resolve(cloneReq);
        } catch (e) {
          // Refresh failed, navigate to login
          await secureStorage.deleteAll();
          appRouter.go('/login');
          return handler.next(err);
        }
      } else {
        // No refresh token, navigate to login
        appRouter.go('/login');
        return handler.next(err);
      }
    }
    super.onError(err, handler);
  }
}
