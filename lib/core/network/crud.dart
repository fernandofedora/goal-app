import 'package:dio/dio.dart';

import 'api_exception.dart';

typedef FromJson<T> = T Function(Map<String, dynamic> json);

/// Envuelve las llamadas REST de un recurso (`/categories`, `/cards`, ...)
/// y normaliza los errores a [ApiException].
class CrudApi<T> {
  const CrudApi(this._dio, this.path, this.fromJson);

  final Dio _dio;
  final String path;
  final FromJson<T> fromJson;

  Future<List<T>> list({Map<String, dynamic>? query}) async =>
      parseList(await listJson(query: query));

  /// Respuesta cruda de `GET path` (para guardarla en caché).
  Future<List<dynamic>> listJson({Map<String, dynamic>? query}) =>
      _guard(() async {
        final res = await _dio.get<List<dynamic>>(path, queryParameters: query);
        return res.data!;
      });

  List<T> parseList(Object? json) => (json as List<dynamic>)
      .map((e) => fromJson(e as Map<String, dynamic>))
      .toList(growable: false);

  Future<T> create(Map<String, dynamic> body) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(path, data: body);
    return fromJson(res.data!);
  });

  Future<T> update(int id, Map<String, dynamic> body) => _guard(() async {
    final res = await _dio.put<Map<String, dynamic>>('$path/$id', data: body);
    return fromJson(res.data!);
  });

  Future<void> delete(int id) => _guard(() => _dio.delete<void>('$path/$id'));

  static Future<R> _guard<R>(Future<R> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
