import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals_app/core/network/api_exception.dart';
import 'package:goals_app/core/network/cached.dart';
import 'package:goals_app/core/storage/prefs.dart';
import 'package:goals_app/features/categories/data/category.dart';
import 'package:goals_app/features/charts/presentation/charts_screen.dart';
import 'package:goals_app/features/savings/data/savings.dart';
import 'package:goals_app/features/scheduled/data/scheduled_payment.dart';
import 'package:goals_app/features/transactions/data/transaction.dart';

import 'helpers.dart';

void main() {
  test('timeline: una serie de 12 meses por categoría, sin las vacías', () {
    final result = parseTimeline({
      'granularity': 'month',
      'series': [
        for (var m = 1; m <= 12; m++)
          {
            'period': '2026-${m.toString().padLeft(2, '0')}',
            'cat_1': m == 3 ? 50 : 0,
            'cat_2': 10,
            'cat_3': 0,
          },
      ],
      'categories': [
        {'id': 1, 'name': 'Food', 'color': '#f59e0b', 'type': 'expense'},
        {'id': 2, 'name': 'Rent', 'color': '#8b5cf6', 'type': 'expense'},
        {'id': 3, 'name': 'Empty', 'color': '#000000', 'type': 'expense'},
      ],
    });
    expect(result.map((s) => s.name), ['Rent', 'Food']);
    expect(result.first.total, 120);
    expect(result.last.values[2], 50);
  });

  test('PlanSummary junta aportes manuales y automáticos por fecha', () {
    final s = PlanSummary.fromJson({
      'totalManual': '100.00',
      'totalAuto': 25,
      'remaining': 375,
      'contributions': [
        {'id': 1, 'amount': '100.00', 'date': '2026-09-01', 'note': 'Inicio'},
      ],
      'autoTransactions': [
        {'id': 9, 'amount': '25.00', 'date': '2026-10-05', 'description': 'X'},
      ],
    });
    expect(s.total, 125);
    expect(s.contributions.map((c) => c.auto), [true, false]);
    expect(s.contributions.first.note, 'X');
  });

  test('pago programado: ids en PascalCase y sin tarjeta en ingresos', () {
    final body = ScheduledPayment.body(
      name: ' Sueldo ',
      type: TxType.income,
      amount: 1000,
      period: RepeatPeriod.biWeekly,
      categoryId: 4,
      method: PaymentMethod.card,
      cardId: 2,
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2027, 10, 1),
      description: '',
    );
    expect(body['name'], 'Sueldo');
    expect(body['period'], 'bi-weekly');
    expect(body['CategoryId'], 4);
    expect(body['paymentMethod'], 'cash');
    expect(body['CardId'], isNull);
    expect(body['description'], isNull);
    expect(body.containsKey('categoryId'), isFalse);
    expect(body['endDate'], '2027-10-01');
    expect(body.containsKey('specificDay'), isFalse);
  });

  test('pago programado sin fecha de fin: null al leer y al enviar', () {
    final p = ScheduledPayment.fromJson({
      'id': 7,
      'name': 'Netflix',
      'type': 'expense',
      'amount': '15.99',
      'period': 'monthly',
      'startDate': '2026-01-10',
      'endDate': null,
      'nextDueDate': '2026-12-10',
      'status': 'active',
      'paymentMethod': 'cash',
    });
    expect(p.endDate, isNull);
    expect(
      ScheduledPayment.fromJson({
        'id': 8,
        'startDate': '2026-01-10',
        'endDate': '2027-01-10',
        'nextDueDate': '2026-12-10',
      }).endDate,
      DateTime(2027, 1, 10),
    );

    final body = ScheduledPayment.body(
      name: 'Netflix',
      type: TxType.expense,
      amount: 15.99,
      period: RepeatPeriod.monthly,
      categoryId: 3,
      method: PaymentMethod.cash,
      startDate: DateTime(2026, 1, 10),
    );
    expect(body.containsKey('endDate'), isTrue);
    expect(body['endDate'], isNull);
  });

  test('ApiException lee `msg` (scheduled-payments) además de `message`', () {
    final options = RequestOptions(path: '/scheduled-payments');
    final e = ApiException.from(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: 400,
          data: {'msg': 'Please enter all required fields'},
        ),
      ),
    );
    expect(e.message, 'Please enter all required fields');
  });

  group('cachedFetch (modo sin conexión)', () {
    late ProviderContainer container;
    late Prefs prefs;
    final probe = FutureProvider.family<List<Category>, bool>((ref, fail) {
      return cachedFetch(
        ref,
        'categories',
        () async {
          if (fail) throw const ApiException(ApiErrorKind.network);
          return [
            {'id': 1, 'name': 'Food', 'color': '#f59e0b', 'type': 'expense'},
          ];
        },
        (json) => (json! as List)
            .map((e) => Category.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    });

    setUp(() async {
      prefs = await memoryPrefs();
      container = await makeContainer(prefs: prefs);
    });

    tearDown(() => container.dispose());

    test('guarda la respuesta y la usa si no hay red', () async {
      final online = await container.read(probe(false).future);
      expect(online.single.name, 'Food');
      expect(container.read(offlineProvider), isFalse);
      expect(jsonDecode(prefs.get(Prefs.anon, 'cache:categories')!), isList);

      final offline = await container.read(probe(true).future);
      expect(offline.single.name, 'Food');
      expect(container.read(offlineProvider), isTrue);
    });

    test('sin copia guardada propaga el error', () async {
      await expectLater(
        container.read(probe(true).future),
        throwsA(isA<ApiException>()),
      );
      expect(container.read(offlineProvider), isFalse);
    });
  });
}
