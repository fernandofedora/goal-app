import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/prefs.dart';
import '../core/utils/currencies.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/session_controller.dart';

const supportedLanguages = ['en', 'es'];

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.locale,
    required this.currencyCode,
  });

  final ThemeMode themeMode;

  /// `null` = idioma del sistema.
  final Locale? locale;
  final String currencyCode;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    String? currencyCode,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    locale: locale ?? this.locale,
    currencyCode: currencyCode ?? this.currencyCode,
  );
}

/// Tema, idioma y moneda del usuario actual.
///
/// Se reconstruye cuando cambia la sesión, así cada cuenta lee sus propias
/// preferencias (`pref:v1:<publicId>:*`). Idioma y moneda también se guardan
/// en el servidor; el tema es solo local.
class SettingsController extends Notifier<AppSettings> {
  String get _scope => ref.read(currentUserProvider)?.publicId ?? Prefs.anon;

  @override
  AppSettings build() {
    final user = ref.watch(currentUserProvider);
    final prefs = ref.watch(prefsProvider);
    final scope = user?.publicId ?? Prefs.anon;

    final language =
        prefs.get(scope, 'language') ??
        user?.language ??
        prefs.get(Prefs.anon, 'language');

    return AppSettings(
      themeMode: _parseTheme(prefs.get(scope, 'theme')),
      locale: supportedLanguages.contains(language) ? Locale(language!) : null,
      currencyCode: currencyFor(prefs.get(scope, 'currency') ?? user?.currency)
          .code,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(prefsProvider).set(_scope, 'theme', mode.name);
  }

  Future<void> setLanguage(String code) async {
    if (!supportedLanguages.contains(code)) return;
    state = state.copyWith(locale: Locale(code));
    await ref.read(prefsProvider).set(_scope, 'language', code);
    _syncToServer(language: code);
  }

  Future<void> setCurrency(String code) async {
    final currency = currencyFor(code);
    state = state.copyWith(currencyCode: currency.code);
    await ref.read(prefsProvider).set(_scope, 'currency', currency.code);
    _syncToServer(currency: currency.code);
  }

  /// Guardado en segundo plano: si falla, la preferencia local sigue
  /// valiendo (mismo criterio que la web).
  void _syncToServer({String? language, String? currency}) {
    if (ref.read(currentUserProvider) == null) return;
    unawaited(
      ref
          .read(authRepositoryProvider)
          .updatePreferences(language: language, currency: currency)
          .catchError((_) {}),
    );
  }

  static ThemeMode _parseTheme(String? value) => ThemeMode.values.firstWhere(
    (m) => m.name == value,
    orElse: () => ThemeMode.system,
  );
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
