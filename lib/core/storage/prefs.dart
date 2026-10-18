import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias de UI por usuario (equivalente a `utils/userStorage.js`).
///
/// Las claves llevan el `publicId` del usuario (`pref:v1:<publicId>:<key>`)
/// para que dos cuentas en el mismo teléfono no compartan preferencias.
/// Sin sesión se usa el scope `anon`.
class Prefs {
  Prefs(this._sp);

  final SharedPreferences _sp;

  static const _prefix = 'pref:v1';
  static const anon = 'anon';

  static String scopedKey(String userId, String key) => '$_prefix:$userId:$key';

  String? get(String userId, String key) =>
      _sp.getString(scopedKey(userId, key));

  Future<void> set(String userId, String key, String value) =>
      _sp.setString(scopedKey(userId, key), value);

  Future<void> remove(String userId, String key) =>
      _sp.remove(scopedKey(userId, key));
}

/// Se sobreescribe en `main()` con la instancia ya cargada.
final prefsProvider = Provider<Prefs>(
  (ref) => throw UnimplementedError('prefsProvider must be overridden'),
);
