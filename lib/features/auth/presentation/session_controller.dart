import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/prefs.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/utils/jwt.dart';
import '../data/auth_repository.dart';
import '../data/auth_user.dart';

sealed class SessionState {
  const SessionState();
}

/// Arranque: todavía leyendo el token guardado.
class SessionLoading extends SessionState {
  const SessionLoading();
}

class SignedOut extends SessionState {
  const SignedOut({this.expired = false});

  /// La sesión terminó por un 401 o por token vencido (no por logout manual).
  final bool expired;
}

class SignedIn extends SessionState {
  const SignedIn(this.user);

  final AuthUser user;
}

class SessionController extends Notifier<SessionState> {
  String? _token;

  /// JWT actual; lo lee el interceptor de dio en cada request.
  String? get token => _token;

  SessionStorage get _storage => ref.read(sessionStorageProvider);
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  SessionState build() {
    Future.microtask(_restore);
    return const SessionLoading();
  }

  Future<void> _restore() async {
    // Tras cada pausa asíncrona: el provider pudo liberarse (p. ej. en tests
    // o si el contenedor se descarta durante el arranque).
    if (!ref.mounted) return;
    final storage = _storage;
    final token = await storage.readToken();
    final user = await storage.readUser();
    if (!ref.mounted) return;
    if (user == null || isTokenExpired(token)) {
      await storage.clear();
      if (!ref.mounted) return;
      state = SignedOut(expired: token != null);
      return;
    }
    _token = token;
    state = SignedIn(user);
    unawaited(refreshProfile());
  }

  Future<void> login(String email, String password) async {
    final result = await _repo.login(email, password);
    _token = result.token;
    await _storage.save(token: result.token, user: result.user);
    state = SignedIn(result.user);
    unawaited(refreshProfile());
  }

  /// Relee `/user/me` (el servidor es la fuente de verdad de idioma y
  /// moneda) y guarda esos valores como preferencias del usuario.
  Future<void> refreshProfile() async {
    final current = state;
    if (current is! SignedIn) return;
    try {
      final fresh = current.user.merge(await _repo.me());
      if (!ref.mounted || state is! SignedIn) return;
      final prefs = ref.read(prefsProvider);
      if (fresh.language != null) {
        await prefs.set(fresh.publicId, 'language', fresh.language!);
      }
      if (fresh.currency != null) {
        await prefs.set(fresh.publicId, 'currency', fresh.currency!);
      }
      await _storage.saveUser(fresh);
      state = SignedIn(fresh);
    } catch (_) {
      // Sin red o error: se sigue con los datos en caché.
    }
  }

  /// Reemplaza los datos del usuario tras editar el perfil.
  Future<void> updateUser(AuthUser user) async {
    final current = state;
    if (current is! SignedIn) return;
    final merged = current.user.merge(user);
    await _storage.saveUser(merged);
    state = SignedIn(merged);
  }

  Future<void> logout() => _signOut(expired: false);

  /// Llamado por el interceptor ante un 401. Solo actúa una vez aunque
  /// lleguen varios 401 a la vez.
  void expire() {
    if (state is SignedIn) unawaited(_signOut(expired: true));
  }

  Future<void> _signOut({required bool expired}) async {
    _token = null;
    state = SignedOut(expired: expired);
    await _storage.clear();
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Usuario actual o `null` sin sesión.
final currentUserProvider = Provider<AuthUser?>((ref) {
  final session = ref.watch(sessionControllerProvider);
  return session is SignedIn ? session.user : null;
});
