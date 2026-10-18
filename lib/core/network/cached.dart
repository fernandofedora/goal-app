import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/session_controller.dart';
import '../storage/prefs.dart';
import 'api_exception.dart';

/// `true` cuando lo que se ve viene de la caché porque no hubo red.
class OfflineController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) {
    if (state != value) state = value;
  }
}

final offlineProvider = NotifierProvider<OfflineController, bool>(
  OfflineController.new,
);

/// Pide JSON al API y guarda la respuesta por usuario. Si falla por red o
/// timeout y hay una copia guardada, la devuelve y marca [offlineProvider].
/// Modo sin conexión de solo lectura: guardar cambios sigue requiriendo red.
Future<T> cachedFetch<T>(
  Ref ref,
  String key,
  Future<Object?> Function() fetchJson,
  T Function(Object? json) parse,
) async {
  final prefs = ref.read(prefsProvider);
  final user = ref.read(currentUserProvider)?.publicId ?? Prefs.anon;
  final cacheKey = 'cache:$key';
  try {
    final json = await fetchJson();
    final result = parse(json);
    await prefs.set(user, cacheKey, jsonEncode(json));
    ref.read(offlineProvider.notifier).set(false);
    return result;
  } on ApiException catch (e) {
    final offline =
        e.kind == ApiErrorKind.network || e.kind == ApiErrorKind.timeout;
    final raw = offline ? prefs.get(user, cacheKey) : null;
    if (raw == null) rethrow;
    ref.read(offlineProvider.notifier).set(true);
    return parse(jsonDecode(raw));
  }
}
