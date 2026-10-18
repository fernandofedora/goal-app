import 'package:dio/dio.dart';

enum ApiErrorKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  badRequest,
  notFound,
  server,
  unknown,
}

/// Error del API normalizado. `message` es el texto que devolvió el servidor
/// (`{ message }`), cuando lo hay.
class ApiException implements Exception {
  const ApiException(this.kind, {this.statusCode, this.message});

  final ApiErrorKind kind;
  final int? statusCode;
  final String? message;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(ApiErrorKind.timeout);
      case DioExceptionType.connectionError:
        return const ApiException(ApiErrorKind.network);
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        // `/scheduled-payments` responde `{ msg }`; el resto `{ message }`.
        final message = data is Map
            ? (data['message'] ?? data['msg']) as String?
            : null;
        return ApiException(
          _kindForStatus(status),
          statusCode: status,
          message: message,
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return ApiException(
          e.error is Exception && e.response == null
              ? ApiErrorKind.network
              : ApiErrorKind.unknown,
        );
    }
  }

  /// Convierte cualquier error a [ApiException] (útil en `catch (e)`).
  static ApiException from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final inner = error.error;
      if (inner is ApiException) return inner;
      return ApiException.fromDio(error);
    }
    return const ApiException(ApiErrorKind.unknown);
  }

  static ApiErrorKind _kindForStatus(int? status) {
    if (status == null) return ApiErrorKind.unknown;
    if (status == 401) return ApiErrorKind.unauthorized;
    if (status == 403) return ApiErrorKind.forbidden;
    if (status == 404) return ApiErrorKind.notFound;
    if (status >= 500) return ApiErrorKind.server;
    if (status >= 400) return ApiErrorKind.badRequest;
    return ApiErrorKind.unknown;
  }

  @override
  String toString() => 'ApiException($kind, $statusCode, $message)';
}
