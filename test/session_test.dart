import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals_app/app/router.dart';
import 'package:goals_app/app/settings_controller.dart';
import 'package:goals_app/features/auth/data/auth_repository.dart';
import 'package:goals_app/features/auth/data/auth_user.dart';
import 'package:goals_app/features/auth/presentation/session_controller.dart';

import 'helpers.dart';

/// Espera a que termine el `_restore()` asíncrono del controller.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('SessionController', () {
    test('sin token guardado → SignedOut', () async {
      final c = await makeContainer();
      c.read(sessionControllerProvider);
      await settle();
      final state = c.read(sessionControllerProvider);
      expect(state, isA<SignedOut>());
      expect((state as SignedOut).expired, isFalse);
    });

    test('token vigente → SignedIn y refresca /user/me', () async {
      final repo = FakeAuthRepository(
        meResult: const AuthUser(
          publicId: 'u-1',
          name: 'Ana Pérez',
          email: 'ana@example.com',
          currency: 'NIO',
          language: 'es',
        ),
      );
      final c = await makeContainer(
        repo: repo,
        storage: MemorySessionStorage(
          token: fakeJwt(
            expiresAt: DateTime.now().add(const Duration(days: 1)),
          ),
          user: testUser,
        ),
      );
      c.read(sessionControllerProvider);
      await settle();
      await settle();
      final state = c.read(sessionControllerProvider);
      expect(state, isA<SignedIn>());
      expect((state as SignedIn).user.currency, 'NIO');
      // El servidor es la fuente de verdad de idioma y moneda.
      final settings = c.read(settingsProvider);
      expect(settings.currencyCode, 'NIO');
      expect(settings.locale, const Locale('es'));
    });

    test('token vencido → SignedOut(expired) y borra la sesión', () async {
      final storage = MemorySessionStorage(
        token: fakeJwt(
          expiresAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        user: testUser,
      );
      final c = await makeContainer(storage: storage);
      c.read(sessionControllerProvider);
      await settle();
      final state = c.read(sessionControllerProvider);
      expect(state, isA<SignedOut>());
      expect((state as SignedOut).expired, isTrue);
      expect(storage.token, isNull);
    });

    test('login guarda token y usuario', () async {
      final storage = MemorySessionStorage();
      final c = await makeContainer(storage: storage);
      c.read(sessionControllerProvider);
      await settle();
      await c.read(sessionControllerProvider.notifier).login('a@b.c', 'pw');
      expect(c.read(sessionControllerProvider), isA<SignedIn>());
      expect(storage.token, isNotNull);
      expect(c.read(sessionControllerProvider.notifier).token, storage.token);
    });

    test('login fallido propaga el error y no abre sesión', () async {
      final c = await makeContainer(
        repo: FakeAuthRepository(
          loginError: const AuthException(AuthError.invalidCredentials),
        ),
      );
      c.read(sessionControllerProvider);
      await settle();
      await expectLater(
        c.read(sessionControllerProvider.notifier).login('a@b.c', 'bad'),
        throwsA(isA<AuthException>()),
      );
      expect(c.read(sessionControllerProvider), isA<SignedOut>());
    });

    test('expire() (401) cierra la sesión marcada como vencida', () async {
      final storage = MemorySessionStorage();
      final c = await makeContainer(storage: storage);
      c.read(sessionControllerProvider);
      await settle();
      final notifier = c.read(sessionControllerProvider.notifier);
      await notifier.login('a@b.c', 'pw');
      notifier.expire();
      notifier.expire(); // varios 401 seguidos: un solo cierre
      await settle();
      final state = c.read(sessionControllerProvider);
      expect(state, isA<SignedOut>());
      expect((state as SignedOut).expired, isTrue);
      expect(notifier.token, isNull);
      expect(storage.token, isNull);
    });
  });

  group('SettingsController', () {
    test('las preferencias no se mezclan entre cuentas', () async {
      final repo = FakeAuthRepository();
      final c = await makeContainer(repo: repo);
      c.read(sessionControllerProvider);
      await settle();
      await c.read(sessionControllerProvider.notifier).login('a@b.c', 'pw');
      await settle();

      await c.read(settingsProvider.notifier).setCurrency('EUR');
      await c.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(c.read(settingsProvider).currencyCode, 'EUR');
      expect(repo.preferenceUpdates.last['currency'], 'EUR');

      await c.read(sessionControllerProvider.notifier).logout();
      final anon = c.read(settingsProvider);
      expect(anon.currencyCode, 'USD');
      expect(anon.themeMode, ThemeMode.system);
    });
  });

  group('sessionRedirect', () {
    const signedIn = SignedIn(testUser);

    test('cargando → splash', () {
      expect(sessionRedirect(const SessionLoading(), '/'), '/splash');
      expect(sessionRedirect(const SessionLoading(), '/splash'), isNull);
    });

    test('sin sesión → login, salvo pantallas de auth', () {
      expect(sessionRedirect(const SignedOut(), '/'), '/login');
      expect(sessionRedirect(const SignedOut(), '/more'), '/login');
      expect(sessionRedirect(const SignedOut(), '/register'), isNull);
      expect(sessionRedirect(const SignedOut(), '/forgot-password'), isNull);
    });

    test('con sesión → fuera de auth y splash', () {
      expect(sessionRedirect(signedIn, '/login'), '/');
      expect(sessionRedirect(signedIn, '/splash'), '/');
      expect(sessionRedirect(signedIn, '/budgets'), isNull);
    });
  });
}
