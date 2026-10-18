import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/cached.dart';
import '../../../core/network/crud.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';

/// Presupuesto total de un mes (`Budget`: mes, año, monto).
class Budget {
  const Budget({
    required this.id,
    required this.month,
    required this.year,
    required this.amount,
  });

  final int id;
  final int month;
  final int year;
  final double amount;

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
    id: json['id'] as int,
    month: toIntOrNull(json['month']) ?? 1,
    year: toIntOrNull(json['year']) ?? 2000,
    amount: toDouble(json['amount']),
  );

  static Map<String, dynamic> body(DateTime month, double amount) => {
    'month': month.month,
    'year': month.year,
    'amount': amount,
  };
}

final budgetsApiProvider = Provider<CrudApi<Budget>>(
  (ref) => CrudApi(ref.watch(dioProvider), '/budgets', Budget.fromJson),
);

final budgetsProvider = FutureProvider<List<Budget>>((ref) {
  ref.watchUserId();
  final api = ref.watch(budgetsApiProvider);
  return cachedFetch(ref, 'budgets', api.listJson, api.parseList);
});
