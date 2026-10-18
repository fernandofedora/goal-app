import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/session_controller.dart';
import '../config/env.dart';

/// Cliente HTTP único de la app (equivalente a `src/api.js` en la web).
///
/// - `baseUrl` = `${API_URL}/api`; las llamadas usan rutas sin `/api`
///   (`dio.get('/transactions')`).
/// - Agrega `Authorization: Bearer <jwt>` cuando hay sesión.
/// - Un 401 fuera de `/auth/*` significa token ausente o inválido: se cierra
///   la sesión y el router manda al login. Las rutas `/auth/*` se excluyen
///   para que un login fallido nunca expulse al usuario de la pantalla.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref.read(sessionControllerProvider.notifier).token;
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) {
        final isAuthFlow = error.requestOptions.path.startsWith('/auth/');
        if (error.response?.statusCode == 401 && !isAuthFlow) {
          ref.read(sessionControllerProvider.notifier).expire();
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});
