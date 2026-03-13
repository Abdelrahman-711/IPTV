import 'package:flutter/foundation.dart';
import '../models/user_data.dart';
import '../services/auth_service.dart';
import '../services/xtream_service.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  XtreamService? _xtreamService;
  AuthResponse? _authResponse;
  AuthState _state = AuthState.initial;
  String _errorMessage = '';

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  AuthState get state => _state;
  String get errorMessage => _errorMessage;
  AuthResponse? get authResponse => _authResponse;
  UserInfo? get userInfo => _authResponse?.userInfo;
  ServerInfo? get serverInfo => _authResponse?.serverInfo;
  XtreamService? get xtreamService => _xtreamService;
  bool get isAuthenticated => _state == AuthState.authenticated;

  String get serverUrl {
    return _xtreamService?.serverUrl ?? '';
  }

  String get username {
    return _xtreamService?.username ?? '';
  }

  String get password {
    return _xtreamService?.password ?? '';
  }

  Future<void> checkSavedLogin() async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      final credentials = await _authService.getCredentials();
      if (credentials == null) {
        _state = AuthState.unauthenticated;
        notifyListeners();
        return;
      }

      await login(
        serverUrl: credentials['serverUrl']!,
        username: credentials['username']!,
        password: credentials['password']!,
        saveCredentials: false,
      );
    } catch (e) {
      _state = AuthState.unauthenticated;
      _errorMessage = '';
      notifyListeners();
    }
  }

  Future<bool> login({
    required String serverUrl,
    required String username,
    required String password,
    bool saveCredentials = true,
  }) async {
    _state = AuthState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _xtreamService?.dispose();
      _xtreamService = XtreamService(
        serverUrl: serverUrl,
        username: username,
        password: password,
      );

      _authResponse = await _xtreamService!.authenticate();

      if (!_authResponse!.isAuthenticated) {
        _state = AuthState.error;
        _errorMessage = 'Authentication failed. Please check your credentials.';
        notifyListeners();
        return false;
      }

      if (_authResponse!.userInfo.isExpired) {
        _state = AuthState.error;
        _errorMessage = 'Your subscription has expired.';
        notifyListeners();
        return false;
      }

      if (!_authResponse!.userInfo.isActive) {
        _state = AuthState.error;
        _errorMessage = 'Your account is not active. Status: ${_authResponse!.userInfo.status}';
        notifyListeners();
        return false;
      }

      if (saveCredentials) {
        await _authService.saveCredentials(
          serverUrl: serverUrl,
          username: username,
          password: password,
        );
        await _authService.saveAuthResponse(_authResponse!);
      }

      _state = AuthState.authenticated;
      notifyListeners();
      return true;
    } on XtreamException catch (e) {
      _state = AuthState.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _state = AuthState.error;
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        _errorMessage = 'Unable to connect to server. Please check the URL and your internet connection.';
      } else {
        _errorMessage = 'Connection failed: ${e.toString()}';
      }
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _xtreamService?.dispose();
    _xtreamService = null;
    _authResponse = null;
    await _authService.clearCredentials();
    _state = AuthState.unauthenticated;
    notifyListeners();
  }

  @override
  void dispose() {
    _xtreamService?.dispose();
    super.dispose();
  }
}
