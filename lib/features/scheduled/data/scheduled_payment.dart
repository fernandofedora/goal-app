import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/cached.dart';
import '../../../core/network/crud.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';
import '../../accounts/data/account.dart';
import '../../cards/data/payment_card.dart';
import '../../categories/data/category.dart';
import '../../transactions/data/transaction.dart';

enum RepeatPeriod {
  daily('daily', 30),
  weekly('weekly', 4.33),
  biWeekly('bi-weekly', 2.17),
  monthly('monthly', 1),
  quarterly('quarterly', 1 / 3),
  yearly('yearly', 1 / 12);

  const RepeatPeriod(this.api, this.perMonth);

  /// Valor en el API.
  final String api;

  /// Veces por mes (mismo cálculo que la web para el estimado mensual).
  final double perMonth;

  static RepeatPeriod parse(Object? v) =>
      values.firstWhere((p) => p.api == v, orElse: () => monthly);
}

/// Pago o ingreso recurrente. El cron del servidor crea el movimiento en
/// cada `nextDueDate` y lo pausa al llegar a `endDate` o si falla.
class ScheduledPayment {
  const ScheduledPayment({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.nextDueDate,
    required this.active,
    required this.paymentMethod,
    this.description,
    this.specificDay,
    this.category,
    this.card,
    this.account,
  });

  final int id;
  final String name;
  final TxType type;
  final double amount;
  final RepeatPeriod period;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime nextDueDate;
  final bool active;
  final PaymentMethod paymentMethod;
  final String? description;
  final int? specificDay;
  final Category? category;
  final PaymentCard? card;
  final Account? account;

  factory ScheduledPayment.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? obj(String key) => json[key] is Map<String, dynamic>
        ? json[key] as Map<String, dynamic>
        : null;
    final category = obj('Category');
    final card = obj('Card');
    final account = obj('Account');
    return ScheduledPayment(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? '',
      type: TxType.parse(json['type']),
      amount: toDouble(json['amount']),
      period: RepeatPeriod.parse(json['period']),
      startDate: parseDateOnly(json['startDate']),
      endDate: parseDateOnly(json['endDate']),
      nextDueDate: parseDateOnly(json['nextDueDate']),
      active: json['status'] != 'paused',
      paymentMethod: PaymentMethod.parse(json['paymentMethod']),
      description: json['description'] as String?,
      specificDay: toIntOrNull(json['specificDay']),
      category: category == null ? null : Category.fromJson(category),
      card: card == null ? null : PaymentCard.fromJson(card),
      account: account == null ? null : Account.fromJson(account),
    );
  }

  /// Cuerpo de `POST/PUT`. Ojo: este recurso usa ids en PascalCase.
  static Map<String, dynamic> body({
    required String name,
    required TxType type,
    required double amount,
    required RepeatPeriod period,
    required int categoryId,
    required PaymentMethod method,
    int? cardId,
    int? accountId,
    required DateTime startDate,
    required DateTime endDate,
    int? specificDay,
    String? description,
  }) {
    final effective = type == TxType.income && method == PaymentMethod.card
        ? PaymentMethod.cash
        : method;
    return {
      'name': name.trim(),
      'type': type.name,
      'amount': amount,
      'period': period.api,
      'CategoryId': categoryId,
      'paymentMethod': effective.name,
      'CardId': effective == PaymentMethod.card ? cardId : null,
      'AccountId': effective == PaymentMethod.account ? accountId : null,
      'startDate': formatDateOnly(startDate),
      'endDate': formatDateOnly(endDate),
      'specificDay': specificDay,
      'description': (description?.trim().isEmpty ?? true)
          ? null
          : description!.trim(),
    };
  }
}

final scheduledApiProvider = Provider<CrudApi<ScheduledPayment>>(
  (ref) => CrudApi(
    ref.watch(dioProvider),
    '/scheduled-payments',
    ScheduledPayment.fromJson,
  ),
);

final scheduledPaymentsProvider = FutureProvider<List<ScheduledPayment>>((
  ref,
) async {
  ref.watchUserId();
  final api = ref.watch(scheduledApiProvider);
  final items = await cachedFetch(
    ref,
    'scheduled',
    api.listJson,
    api.parseList,
  );
  return [...items]..sort((a, b) {
    if (a.active != b.active) return a.active ? -1 : 1;
    return a.nextDueDate.compareTo(b.nextDueDate);
  });
});

/// Pausar o reanudar (el servidor acepta `PUT` solo con `status`, igual
/// que hace la web).
Future<void> setScheduledActive(Ref ref, int id, bool active) async {
  try {
    await ref
        .read(dioProvider)
        .put<void>(
          '/scheduled-payments/$id',
          data: {'status': active ? 'active' : 'paused'},
        );
  } on DioException catch (e) {
    throw ApiException.from(e);
  }
}

final scheduledStatusProvider = Provider<Future<void> Function(int, bool)>(
  (ref) =>
      (id, active) => setScheduledActive(ref, id, active),
);
