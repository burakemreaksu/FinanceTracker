
import 'package:dio/dio.dart';
import 'package:finance_tracker_app/core/constants.dart';
import 'package:finance_tracker_app/core/secure_storage_service.dart';

class DioClient {
  late final Dio dio;
  final SecureStorageService _storageService = SecureStorageService();

  DioClient() {
    dio = Dio(BaseOptions(
      baseUrl: Constants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'}
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final accessToken = await _storageService.getAccessToken();
        if (accessToken != null) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
        return handler.next(options);
      },

      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            final token = await _storageService.getAccessToken();
            error.requestOptions.headers['Authorization'] = 'Bearer $token';

            final response = await dio.fetch(error.requestOptions);
            return handler.resolve(response);
            }
          else {
            await _storageService.clearTokens();
          }
        }
        return handler.next(error);
      },
    ));



  }

  Future<bool> _refreshToken() async {


    try {
     final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await Dio().post('${Constants.baseUrl}/auth/refresh', data: {
        'refreshToken': refreshToken},);

      await _storageService.saveTokens(accessToken: response.data['accessToken'], refreshToken: response.data['refreshToken']);
      return true;
    } catch (_) {
      return false;
    }
  }
}