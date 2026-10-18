import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals_app/app/app.dart';
import 'package:goals_app/core/storage/prefs.dart';
import 'package:goals_app/core/storage/session_storage.dart';
import 'package:goals_app/features/auth/data/auth_repository.dart';

import 'helpers.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  FakeAuthRepository? repo,
  MemorySessionStorage? storage,
  Map<String, Object> prefs = const {},
}) async {
  final p = await memoryPrefs(prefs);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sessionStorageProvider.overrideWithValue(
          storage ?? MemorySessionStorage(),
        ),
        authRepositoryProvider.overrideWithValue(repo ?? FakeAuthRepository()),
        prefsProvider.overrideWithValue(p),
      ],
      child: const GoalsApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> settleFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  // Idioma fijo para que los textos sean predecibles.
  const en = {'pref:v1:anon:language': 'en'};

  testWidgets('sin sesión arranca en el login', (tester) async {
    await pumpApp(tester, prefs: en);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets('valida los campos antes de llamar al API', (tester) async {
    await pumpApp(tester, prefs: en);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(2));
  });

  testWidgets('credenciales inválidas muestran el error', (tester) async {
    await pumpApp(
      tester,
      prefs: en,
      repo: FakeAuthRepository(
        loginError: const AuthException(AuthError.invalidCredentials),
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.co');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password'), findsOneWidget);
  });

  testWidgets('login correcto lleva al inicio con la barra inferior', (
    tester,
  ) async {
    await pumpApp(tester, prefs: en);
    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.co');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    // El inicio tiene skeletons animados: pumpAndSettle no terminaría.
    await settleFrames(tester);

    expect(find.text('Hi, Ana'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('More'));
    await settleFrames(tester);
    await tester.scrollUntilVisible(
      find.text('Sign out'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('en español muestra los textos traducidos', (tester) async {
    await pumpApp(tester, prefs: {'pref:v1:anon:language': 'es'});
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
  });
}
