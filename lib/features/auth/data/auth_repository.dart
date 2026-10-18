import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'auth_user.dart';

enum AuthError {
  invalidCredentials,
  emailNotVerified,
  accountDisabled,
  emailTaken,
}

/// Error de negocio de los endpoints `/auth/*`. El servidor responde mensajes
/// fijos en español, así que se traducen a un código para mostrarlos en el
/// idioma del usuario.
class AuthException implements Exception {
  const AuthException(this.error);

  final AuthError error;

  @override
  String toString() => 'AuthException($error)';
}

class LoginResult {
  const LoginResult(this.token, this.user);

  final String token;
  final AuthUser user;
}

class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  Future<LoginResult> login(String email, String password) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      );
      final data = res.data!;
      return LoginResult(
        data['token'] as String,
        AuthUser.fromJson(data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      final api = ApiException.from(e);
      if (api.kind == ApiErrorKind.badRequest) {
        throw const AuthException(AuthError.invalidCredentials);
      }
      if (api.kind == ApiErrorKind.forbidden) {
        // 403: cuenta sin verificar ("...verifica tu correo...") o desactivada.
        final unverified = (api.message ?? '').toLowerCase().contains(
          'verifica',
        );
        throw AuthException(
          unverified ? AuthError.emailNotVerified : AuthError.accountDisabled,
        );
      }
      throw api;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _dio.post<void>(
        '/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
    } on DioException catch (e) {
      final api = ApiException.from(e);
      if (api.kind == ApiErrorKind.badRequest) {
        throw const AuthException(AuthError.emailTaken);
      }
      throw api;
    }
  }

  /// Envía el correo con el enlace de recuperación (se abre en la web).
  Future<void> startPasswordReset(String email) async {
    try {
      await _dio.post<void>('/auth/reset-start', data: {'email': email.trim()});
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<AuthUser> me() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/user/me');
      return AuthUser.fromJson(res.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `PUT /user/profile`. Cambiar el correo exige la contraseña actual.
  Future<AuthUser> updateProfile({
    required String name,
    required String email,
    String? currentPassword,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/user/profile',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          if (currentPassword != null && currentPassword.isNotEmpty)
            'currentPassword': currentPassword,
        },
      );
      return AuthUser.fromJson(res.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.post<void>(
        '/user/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// Guarda idioma y/o moneda en el perfil del servidor.
  Future<void> updatePreferences({String? language, String? currency}) async {
    try {
      await _dio.put<void>(
        '/user/profile',
        data: {'language': ?language, 'currency': ?currency},
      );
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
