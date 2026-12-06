import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:final_project/providers/auth_provider.dart';
import 'package:final_project/services/api_service.dart';
import 'package:final_project/services/secure_storage_service.dart';

/// Фейковый сервер входа: принимает только тестовый аккаунт.
final _fakeAuthClient = MockClient((request) async {
  final body = jsonDecode(request.body) as Map<String, dynamic>;
  if (body['username'] == 'emilys' && body['password'] == 'emilyspass') {
    return http.Response(jsonEncode({'accessToken': 'fake-jwt'}), 200);
  }
  return http.Response('{"message":"Invalid credentials"}', 400);
});

AuthProvider _auth(SecureStorageService storage) => AuthProvider(
  api: ApiService(client: _fakeAuthClient),
  secureStorage: storage,
);

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('successful login saves token to secure storage', () async {
    final storage = SecureStorageService();
    final auth = _auth(storage);

    final ok = await auth.login('emilys', 'emilyspass');

    expect(ok, isTrue);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.username, 'emilys');
    expect(auth.isLoading, isFalse);

    final saved = await storage.readSession();
    expect(saved?.token, 'fake-jwt');
  });

  test('wrong password shows error and saves nothing', () async {
    final storage = SecureStorageService();
    final auth = _auth(storage);

    final ok = await auth.login('emilys', 'wrong');

    expect(ok, isFalse);
    expect(auth.isLoggedIn, isFalse);
    expect(auth.errorMessage, 'Неверный логин или пароль.');
    expect(await storage.readSession(), isNull);
  });

  test('session survives restart, logout removes it', () async {
    final storage = SecureStorageService();
    await _auth(storage).login('emilys', 'emilyspass');

    // «Перезапуск»: читаем сессию, как в main().
    final restored = AuthProvider(
      secureStorage: storage,
      initialSession: await storage.readSession(),
    );
    expect(restored.isLoggedIn, isTrue);

    await restored.logout();
    expect(restored.isLoggedIn, isFalse);
    expect(await storage.readSession(), isNull);
  });
}
