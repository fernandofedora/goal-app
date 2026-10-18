import 'dart:convert';

/// Margen para absorber diferencias de reloj entre el teléfono y el servidor.
const _clockSkewLeeway = Duration(seconds: 60);

/// Revisión de expiración solo para UX (igual que `utils/session.js` en la web):
/// el servidor sigue validando la firma en cada request. Falla cerrado: un
/// token vacío, mal formado o sin `exp` cuenta como expirado.
bool isTokenExpired(String? token, {DateTime? now}) {
  if (token == null || token.isEmpty) return true;
  try {
    final parts = token.split('.');
    if (parts.length != 3) return true;
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    final exp = payload is Map ? payload['exp'] : null;
    if (exp is! num) return true;
    final expiresAt = DateTime.fromMillisecondsSinceEpoch(
      exp.toInt() * 1000,
      isUtc: true,
    );
    return (now ?? DateTime.now()).toUtc().isAfter(
      expiresAt.add(_clockSkewLeeway),
    );
  } catch (_) {
    return true;
  }
}
