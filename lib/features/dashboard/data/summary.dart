import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/cached.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';

class CategorySpend {
  const CategorySpend({
    required this.name,
    required this.amount,
    required this.color,
    this.monthlyBudget,
  });

  final String name;
  final double amount;
  final Color color;
  final double? monthlyBudget;

  factory CategorySpend.fromJson(Map<String, dynamic> json) => CategorySpend(
    name: (json['name'] as String?) ?? '',
    amount: toDouble(json['amount']),
    color: parseHexColor(json['color']),
    monthlyBudget: toDoubleOrNull(json['monthlyBudget']),
  );
}

/// Respuesta de `GET /stats/summary?period=YYYY-MM` (solo lo que usa la app).
class Summary {
  const Summary({
    required this.income,
    required this.expense,
    required this.balance,
    required this.categories,
    this.budgetAmount,
  });

  final double income;
  final double expense;
  final double balance;

  /// Gasto por categoría, de mayor a menor.
  final List<CategorySpend> categories;

  /// Presupuesto total del mes, si existe.
  final double? budgetAmount;

  factory Summary.fromJson(Map<String, dynamic> json) {
    final totals = (json['totals'] as Map<String, dynamic>?) ?? const {};
    final categories =
        ((json['categories'] as List<dynamic>?) ?? const [])
            .map((e) => CategorySpend.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.amount.compareTo(a.amount));
    return Summary(
      income: toDouble(totals['income']),
      expense: toDouble(totals['expense']),
      balance: toDouble(totals['balance']),
      categories: categories,
      budgetAmount: toDoubleOrNull(json['budgetAmount']),
    );
  }
}

final summaryProvider = FutureProvider.family<Summary, String>((
  ref,
  period,
) async {
  ref.watchUserId();
  final dio = ref.watch(dioProvider);
  return cachedFetch(ref, 'summary:$period', () async {
    try {
      final res = await dio.get<Map<String, dynamic>>(
        '/stats/summary',
        queryParameters: {'period': period},
      );
      return res.data;
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }, (json) => Summary.fromJson(json! as Map<String, dynamic>));
});
