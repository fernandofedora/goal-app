/// Configuración por entorno, inyectada en build con `--dart-define`.
///
/// `API_URL` es la raíz del servidor **sin** el sufijo `/api`
/// (mismo criterio que `VITE_API_URL` en la web). Por defecto apunta al
/// goals-server local visto desde el emulador de Android.
abstract final class Env {
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );

  /// Base que usa el cliente HTTP: `${apiUrl}/api`.
  static String get apiBaseUrl {
    final root = apiUrl.endsWith('/')
        ? apiUrl.substring(0, apiUrl.length - 1)
        : apiUrl;
    return '$root/api';
  }
}
