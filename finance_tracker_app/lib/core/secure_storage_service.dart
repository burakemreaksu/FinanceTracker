import 'package:finance_tracker_app/core/constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {

    await _storage.write(key: Constants.accessTokenKey, value: accessToken);
    await _storage.write(key: Constants.refreshTokenKey, value: refreshToken);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: Constants.accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: Constants.refreshTokenKey);
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: Constants.accessTokenKey);
    await _storage.delete(key: Constants.refreshTokenKey);
  }
  

}
