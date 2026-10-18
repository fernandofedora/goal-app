import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goals_app/core/storage/prefs.dart';
import 'package:goals_app/core/storage/session_storage.dart';
import 'package:goals_app/features/auth/data/auth_repository.dart';
import 'package:goals_app/features/auth/data/auth_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

const testUser = AuthUser(
  publicId: 'u-1',
  name: 'Ana Pérez',
  email: 'ana@example.com',
);

/// JWT sin firma válida (el cliente solo lee `exp`).
String fakeJwt({required DateTime expiresAt}) {
  String part(Map<String, Object> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256'})}.${part({'id': 1, 'exp': exp})}.sig';
}

class MemorySessionStorage extends SessionStorage {
  MemorySessionStorage({this.token, this.user});

  String? token;
  AuthUser? user;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<AuthUser?> readUser() async => user;

  @override
  Future<void> save({required String token, required AuthUser user}) async {
    this.token = token;
    this.user = user;
  }

  @override
  Future<void> saveUser(AuthUser user) async => this.user = user;

  @override
  Future<void> clear() async {
    token = null;
    user = null;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.loginError, this.meResult});

  Object? loginError;
  AuthUser? meResult;
  final List<Map<String, String?>> preferenceUpdates = [];

  @override
  Future<LoginResult> login(String email, String password) async {
    if (loginError != null) throw loginError!;
    return LoginResult(
      fakeJwt(expiresAt: DateTime.now().add(const Duration(days: 7))),
      testUser,
    );
  }

  @override
  Future<AuthUser> me() async => meResult ?? testUser;

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> startPasswordReset(String email) async {}

  @override
  Future<AuthUser> updateProfile({
    required String name,
    required String email,
    String? currentPassword,
  }) async => AuthUser(publicId: testUser.publicId, name: name, email: email);

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<void> updatePreferences({String? language, String? currency}) async {
    preferenceUpdates.add({'language': language, 'currency': currency});
  }
}

Future<Prefs> memoryPrefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return Prefs(await SharedPreferences.getInstance());
}

Future<ProviderContainer> makeContainer({
  MemorySessionStorage? storage,
  FakeAuthRepository? repo,
  Prefs? prefs,
}) async {
  final container = ProviderContainer(
    // Igual que en main(): sin reintentos automáticos.
    retry: (_, _) => null,
    overrides: [
      sessionStorageProvider.overrideWithValue(
        storage ?? MemorySessionStorage(),
      ),
      authRepositoryProvider.overrideWithValue(repo ?? FakeAuthRepository()),
      prefsProvider.overrideWithValue(prefs ?? await memoryPrefs()),
    ],
  );
  return container;
}
