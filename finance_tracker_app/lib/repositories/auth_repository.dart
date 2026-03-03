import 'package:finance_tracker_app/core/dio_client.dart';
import 'package:finance_tracker_app/core/secure_storage_service.dart';
import 'package:finance_tracker_app/models/auth_response.dart';

class AuthRepository {
  final DioClient _dioClient;
  final SecureStorageService _storageService;

  AuthRepository(this._dioClient, this._storageService);

  Future<AuthResponse> login(String email, String password) async {
    final response = await _dioClient.dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    return AuthResponse.fromJson(response.data);

  }

  Future<AuthResponse> register(String fullName, String email, String password) async {
    final response = await _dioClient.dio.post('/auth/register', data: {
      'fullName': fullName,
      'email': email,
      'password': password,
      'currency': 'TRY',
    });

    return AuthResponse.fromJson(response.data);
  }

  Future<bool> isLoggedIn() async {
    final accessToken = await _storageService.getAccessToken();
    return accessToken != null;
  }

  Future<void> logout() async {
    await _storageService.clearTokens();
  }
  
}