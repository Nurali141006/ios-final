import 'package:flutter/foundation.dart';

import '../services/api_service.dart';
import '../services/secure_storage_service.dart';

/// Состояние входа пользователя.
class AuthProvider extends ChangeNotifier {
  final ApiService _api;
  final SecureStorageService _secureStorage;

  AuthSession? _session;
  bool _isLoading = false;
  String? _errorMessage;

  /// [initialSession] читается из защищённого хранилища в main()
  /// до runApp(), поэтому после перезапуска пользователь уже вошёл.
  AuthProvider({
    ApiService? api,
    SecureStorageService? secureStorage,
    AuthSession? initialSession,
  }) : _api = api ?? ApiService(),
       _secureStorage = secureStorage ?? SecureStorageService(),
       _session = initialSession;

  bool get isLoggedIn => _session != null;
  String? get username => _session?.username;
  String? get token => _session?.token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Возвращает true, если вход успешен.
  Future<bool> login(String username, String password) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _api.login(username.trim(), password);
      final session = AuthSession(token: token, username: username.trim());
      await _secureStorage.saveSession(session);
      _session = session;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      // Например, ошибка записи в защищённое хранилище.
      _errorMessage = 'Не удалось сохранить вход. Попробуйте ещё раз.';
      return false;
    } finally {
      // finally выполняется в любом случае — спиннер не зависнет.
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _session = null;
    notifyListeners();
    await _secureStorage.clearSession();
  }

  /// Убрать старую ошибку, когда пользователь начал вводить заново.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
