import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals_app/core/config/env.dart';
import 'package:goals_app/core/network/api_exception.dart';
import 'package:goals_app/core/storage/prefs.dart';
import 'package:goals_app/core/utils/currencies.dart';
import 'package:goals_app/core/utils/jwt.dart';
import 'package:goals_app/core/utils/money.dart';

import 'helpers.dart';

void main() {
  group('Env', () {
    test('apiBaseUrl agrega /api una sola vez', () {
      expect(Env.apiBaseUrl, endsWith('/api'));
      expect(Env.apiBaseUrl, isNot(contains('/api/api')));
    });
  });

  group('isTokenExpired', () {
    test('token vigente', () {
      final token = fakeJwt(
        expiresAt: DateTime.now().add(const Duration(days: 1)),
      );
      expect(isTokenExpired(token), isFalse);
    });

    test('token vencido (más allá del margen de 60 s)', () {
      final token = fakeJwt(
        expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      expect(isTokenExpired(token), isTrue);
    });

    test('dentro del margen de reloj sigue valiendo', () {
      final token = fakeJwt(
        expiresAt: DateTime.now().subtract(const Duration(seconds: 30)),
      );
      expect(isTokenExpired(token), isFalse);
    });

    test('nulo o mal formado cuenta como vencido', () {
      expect(isTokenExpired(null), isTrue);
      expect(isTokenExpired(''), isTrue);
      expect(isTokenExpired('abc'), isTrue);
      expect(isTokenExpired('a.b.c'), isTrue);
    });
  });

  group('ApiException', () {
    DioException response(int status, [Object? data]) {
      final options = RequestOptions(path: '/x');
      return DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: status,
          data: data,
        ),
      );
    }

    test('lee el message del servidor', () {
      final e = ApiException.from(response(400, {'message': 'Nope'}));
      expect(e.kind, ApiErrorKind.badRequest);
      expect(e.message, 'Nope');
    });

    test('clasifica por status', () {
      expect(ApiException.from(response(401)).kind, ApiErrorKind.unauthorized);
      expect(ApiException.from(response(403)).kind, ApiErrorKind.forbidden);
      expect(ApiException.from(response(404)).kind, ApiErrorKind.notFound);
      expect(ApiException.from(response(500)).kind, ApiErrorKind.server);
    });

    test('errores de red y timeout', () {
      final options = RequestOptions(path: '/x');
      expect(
        ApiException.from(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          ),
        ).kind,
        ApiErrorKind.network,
      );
      expect(
        ApiException.from(
          DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          ),
        ).kind,
        ApiErrorKind.timeout,
      );
    });
  });

  group('Prefs', () {
    test('las claves llevan el usuario (pref:v1:<id>:<key>)', () async {
      final prefs = await memoryPrefs();
      await prefs.set('u-1', 'currency', 'EUR');
      expect(prefs.get('u-1', 'currency'), 'EUR');
      expect(prefs.get('u-2', 'currency'), isNull);
      expect(Prefs.scopedKey('u-1', 'currency'), 'pref:v1:u-1:currency');
    });
  });

  group('money', () {
    test('usa símbolo de la moneda y separadores del idioma', () {
      expect(
        formatMoney(1245.3, currencyCode: 'USD', locale: 'en'),
        r'$1,245.30',
      );
      expect(
        formatMoney(1245.3, currencyCode: 'EUR', locale: 'es'),
        '€1.245,30',
      );
    });

    test('signos', () {
      expect(formatMoney(-5, currencyCode: 'USD', locale: 'en'), r'− $5.00');
      expect(
        formatMoney(5, currencyCode: 'USD', locale: 'en', showSign: true),
        r'+ $5.00',
      );
    });

    test('código desconocido cae en USD', () {
      expect(currencyFor('XXX').code, 'USD');
      expect(currencyFor('NIO').symbol, r'C$');
    });
  });
}
