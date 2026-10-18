import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/cached.dart';
import '../../../core/network/crud.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';
import '../../categories/data/category.dart';

class SavingsPlan {
  const SavingsPlan({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.archived,
    this.linkedCategory,
  });

  final int id;
  final String name;
  final double targetAmount;
  final bool archived;

  /// Los movimientos de esta categoría suman como aportes automáticos.
  final Category? linkedCategory;

  factory SavingsPlan.fromJson(Map<String, dynamic> json) {
    final linked = json['linkedCategory'];
    return SavingsPlan(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? '',
      targetAmount: toDouble(json['targetAmount']),
      archived: json['status'] == 'archived',
      linkedCategory: linked is Map<String, dynamic>
          ? Category.fromJson(linked)
          : null,
    );
  }

  static Map<String, dynamic> body({
    required String name,
    required double targetAmount,
    int? linkedCategoryId,
    bool archived = false,
  }) => {
    'name': name.trim(),
    'targetAmount': targetAmount,
    'linkedCategoryId': linkedCategoryId,
    'status': archived ? 'archived' : 'active',
  };
}

/// Aporte: manual (`SavingsContribution`) o automático (movimiento de la
/// categoría vinculada; no se edita desde aquí).
class Contribution {
  const Contribution({
    required this.id,
    required this.amount,
    required this.date,
    this.note,
    this.auto = false,
  });

  final int id;
  final double amount;
  final DateTime date;
  final String? note;
  final bool auto;

  factory Contribution.fromJson(
    Map<String, dynamic> json, {
    bool auto = false,
  }) => Contribution(
    id: json['id'] as int,
    amount: toDouble(json['amount']),
    date: parseDateOnly(json['date']),
    note: (auto ? json['description'] : json['note']) as String?,
    auto: auto,
  );

  static Map<String, dynamic> body({
    required int planId,
    required double amount,
    required DateTime date,
    String? note,
  }) => {
    'planId': planId,
    'amount': amount,
    'date': formatDateOnly(date),
    'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
  };
}

/// `GET /savings/plans/:id/summary`.
class PlanSummary {
  const PlanSummary({
    required this.totalManual,
    required this.totalAuto,
    required this.remaining,
    required this.contributions,
  });

  final double totalManual;
  final double totalAuto;
  final double remaining;

  /// Manuales y automáticos juntos, del más reciente al más antiguo.
  final List<Contribution> contributions;

  double get total => totalManual + totalAuto;

  factory PlanSummary.fromJson(Map<String, dynamic> json) {
    List<dynamic> list(String key) => (json[key] as List<dynamic>?) ?? const [];
    final items = [
      for (final c in list('contributions'))
        Contribution.fromJson(c as Map<String, dynamic>),
      for (final t in list('autoTransactions'))
        Contribution.fromJson(t as Map<String, dynamic>, auto: true),
    ]..sort((a, b) => b.date.compareTo(a.date));
    return PlanSummary(
      totalManual: toDouble(json['totalManual']),
      totalAuto: toDouble(json['totalAuto']),
      remaining: toDouble(json['remaining']),
      contributions: items,
    );
  }
}

final savingsPlansApiProvider = Provider<CrudApi<SavingsPlan>>(
  (ref) =>
      CrudApi(ref.watch(dioProvider), '/savings/plans', SavingsPlan.fromJson),
);

final contributionsApiProvider = Provider<CrudApi<Contribution>>(
  (ref) => CrudApi(
    ref.watch(dioProvider),
    '/savings/contributions',
    Contribution.fromJson,
  ),
);

final savingsPlansProvider = FutureProvider<List<SavingsPlan>>((ref) {
  ref.watchUserId();
  final api = ref.watch(savingsPlansApiProvider);
  return cachedFetch(ref, 'savings', api.listJson, api.parseList);
});

final planSummaryProvider = FutureProvider.family<PlanSummary, int>((
  ref,
  planId,
) {
  ref.watchUserId();
  final dio = ref.watch(dioProvider);
  return cachedFetch(ref, 'savings:$planId', () async {
    try {
      final res = await dio.get<Map<String, dynamic>>(
        '/savings/plans/$planId/summary',
      );
      return res.data;
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }, (json) => PlanSummary.fromJson(json! as Map<String, dynamic>));
});
