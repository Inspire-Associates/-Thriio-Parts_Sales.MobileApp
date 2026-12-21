import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the session tokens in the Keychain (iOS) / Keystore (Android).
class SecureTokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _accessKey = 'thriio_access_token';
  static const String _refreshKey = 'thriio_refresh_token';

  static const String _userKey = 'thriio_user';

  final FlutterSecureStorage _storage;

  /// The signed-in user's profile (JSON), shown before the API answers.
  Future<void> saveUser(String json) =>
      _storage.write(key: _userKey, value: json);

  Future<String?> readUser() => _storage.read(key: _userKey);

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _userKey);
  }
}
