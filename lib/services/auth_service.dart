import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_data.dart';

class AuthService {
  static const _keyServerUrl = 'server_url';
  static const _keyUsername = 'username';
  static const _keyPassword = 'password';
  static const _keyAuthResponse = 'auth_response';
  static const _keyParentalPin = 'parental_pin';

  final FlutterSecureStorage _storage;

  AuthService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  Future<void> saveCredentials({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    await _storage.write(key: _keyServerUrl, value: serverUrl);
    await _storage.write(key: _keyUsername, value: username);
    await _storage.write(key: _keyPassword, value: password);
  }

  Future<Map<String, String>?> getCredentials() async {
    final serverUrl = await _storage.read(key: _keyServerUrl);
    final username = await _storage.read(key: _keyUsername);
    final password = await _storage.read(key: _keyPassword);

    if (serverUrl == null || username == null || password == null) {
      return null;
    }

    return {
      'serverUrl': serverUrl,
      'username': username,
      'password': password,
    };
  }

  Future<void> saveAuthResponse(AuthResponse response) async {
    final jsonStr = json.encode({
      'user_info': {
        'username': response.userInfo.username,
        'password': response.userInfo.password,
        'auth': response.userInfo.auth,
        'status': response.userInfo.status,
        'exp_date': response.userInfo.expDate,
        'is_trial': response.userInfo.isTrial,
        'active_cons': response.userInfo.activeCons,
        'created_at': response.userInfo.createdAt,
        'max_connections': response.userInfo.maxConnections,
        'message': response.userInfo.message,
      },
      'server_info': {
        'url': response.serverInfo.url,
        'port': response.serverInfo.port,
        'server_protocol': response.serverInfo.serverProtocol,
        'timezone': response.serverInfo.timezone,
      },
    });
    await _storage.write(key: _keyAuthResponse, value: jsonStr);
  }

  Future<AuthResponse?> getSavedAuthResponse() async {
    final jsonStr = await _storage.read(key: _keyAuthResponse);
    if (jsonStr == null) return null;

    try {
      final data = json.decode(jsonStr) as Map<String, dynamic>;
      return AuthResponse.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCredentials() async {
    await _storage.delete(key: _keyServerUrl);
    await _storage.delete(key: _keyUsername);
    await _storage.delete(key: _keyPassword);
    await _storage.delete(key: _keyAuthResponse);
  }

  Future<bool> hasCredentials() async {
    final creds = await getCredentials();
    return creds != null;
  }

  // Parental Controls
  Future<void> setParentalPin(String pin) async {
    await _storage.write(key: _keyParentalPin, value: pin);
  }

  Future<String?> getParentalPin() async {
    return _storage.read(key: _keyParentalPin);
  }

  Future<bool> hasParentalPin() async {
    final pin = await _storage.read(key: _keyParentalPin);
    return pin != null && pin.isNotEmpty;
  }

  Future<bool> verifyParentalPin(String pin) async {
    final savedPin = await _storage.read(key: _keyParentalPin);
    return savedPin == pin;
  }

  Future<void> removeParentalPin() async {
    await _storage.delete(key: _keyParentalPin);
  }
}
