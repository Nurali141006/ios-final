import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Сохранённая сессия: токен и имя пользователя.
class AuthSession {
  final String token;
  final String username;

  const AuthSession({required this.token, required this.username});
}

/// Зашифрованное хранилище для токена.
///
/// В отличие от SharedPreferences (обычный файл на диске), данные
/// шифруются: на iOS лежат в Keychain, на Android — зашифрованы ключом
/// из Android Keystore. Поэтому токен храним здесь, а корзину и тему —
/// в SharedPreferences: они не секретные.
class SecureStorageService {
  static const String _tokenKey = 'auth_token';
  static const String _usernameKey = 'auth_username';

  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  /// Читает сессию. null — пользователь не входил.
  /// Ошибку чтения (например, повреждённый ключ после переустановки)
  /// не пробрасываем: приложение просто стартует без входа, а не падает.
  Future<AuthSession?> readSession() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final username = await _storage.read(key: _usernameKey);
      if (token == null || username == null) return null;
      return AuthSession(token: token, username: username);
    } catch (e) {
      debugPrint('Не удалось прочитать токен: $e');
      return null;
    }
  }

  Future<void> saveSession(AuthSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _usernameKey, value: session.username);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _usernameKey);
  }
}
