import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/selected_month.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/cached.dart';
import '../../../core/network/crud.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';
import '../../accounts/data/account.dart';
import '../../cards/data/payment_card.dart';
import '../../categories/data/category.dart';

enum PaymentMethod {
  cash,
  card,
  account;

  static PaymentMethod parse(Object? v) =>
      values.firstWhere((m) => m.name == v, orElse: () => cash);
}

class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.description,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    this.category,
    this.card,
    this.account,
  });

  final int id;
  final TxType type;
  final String description;
  final double amount;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final Category? category;
  final PaymentCard? card;
  final Account? account;

  bool get isIncome => type == TxType.income;

  factory Transaction.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? obj(String key) => json[key] is Map<String, dynamic>
        ? json[key] as Map<String, dynamic>
        : null;
    final category = obj('Category');
    final card = obj('Card');
    final account = obj('Account');
    return Transaction(
      id: json['id'] as int,
      type: TxType.parse(json['type']),
      description: (json['description'] as String?) ?? '',
      amount: toDouble(json['amount']),
      date: parseDateOnly(json['date']),
      paymentMethod: PaymentMethod.parse(json['paymentMethod']),
      category: category == null ? null : Category.fromJson(category),
      card: card == null ? null : PaymentCard.fromJson(card),
      account: account == null ? null : Account.fromJson(account),
    );
  }
}

/// Cuerpo de `POST/PUT /transactions`, con las mismas reglas que la web:
/// un ingreso nunca lleva tarjeta, y solo se envía el id que corresponde al
/// método de pago.
Map<String, dynamic> transactionBody({
  required TxType type,
  required String description,
  required double amount,
  required DateTime date,
  required PaymentMethod method,
  int? categoryId,
  int? cardId,
  int? accountId,
}) {
  final effective = type == TxType.income && method == PaymentMethod.card
      ? PaymentMethod.cash
      : method;
  return {
    'type': type.name,
    'description': description.trim(),
    'amount': amount,
    'date': formatDateOnly(date),
    'paymentMethod': effective.name,
    'categoryId': categoryId,
    'cardId': effective == PaymentMethod.card ? cardId : null,
    'accountId': effective == PaymentMethod.account ? accountId : null,
  };
}

final transactionsApiProvider = Provider<CrudApi<Transaction>>(
  (ref) =>
      CrudApi(ref.watch(dioProvider), '/transactions', Transaction.fromJson),
);

/// Historial general completo (ya ordenado por fecha desc. en el servidor;
/// excluye cuentas "no integrar"). Se filtra en el cliente, como la web.
final transactionsProvider = FutureProvider<List<Transaction>>((ref) {
  ref.watchUserId();
  final api = ref.watch(transactionsApiProvider);
  return cachedFetch(ref, 'transactions', api.listJson, api.parseList);
});

/// Movimientos del mes seleccionado.
final monthTransactionsProvider = Provider<AsyncValue<List<Transaction>>>((
  ref,
) {
  final month = ref.watch(selectedMonthProvider);
  return ref
      .watch(transactionsProvider)
      .whenData(
        (items) => items
            .where((t) => isSameMonth(t.date, month))
            .toList(growable: false),
      );
});

/// Ids de categorías ordenados por uso (para mostrar primero las frecuentes).
final categoryUsageProvider = Provider<Map<int, int>>((ref) {
  final items = ref.watch(transactionsProvider).value ?? const [];
  final counts = <int, int>{};
  for (final t in items.take(200)) {
    final id = t.category?.id;
    if (id != null) counts[id] = (counts[id] ?? 0) + 1;
  }
  return counts;
});
