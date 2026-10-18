import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/cached.dart';
import '../../../core/network/crud.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';

enum TxType {
  expense,
  income;

  static TxType parse(Object? v) => v == 'income' ? income : expense;
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.color,
    required this.type,
    this.monthlyBudget,
  });

  final int id;
  final String name;
  final Color color;
  final TxType type;

  /// Límite mensual opcional (solo tiene sentido en gastos).
  final double? monthlyBudget;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as int,
    name: (json['name'] as String?) ?? '',
    color: parseHexColor(json['color']),
    type: TxType.parse(json['type']),
    monthlyBudget: toDoubleOrNull(json['monthlyBudget']),
  );

  static Map<String, dynamic> body({
    required String name,
    required Color color,
    required TxType type,
    double? monthlyBudget,
  }) => {
    'name': name.trim(),
    'color': toHexColor(color),
    'type': type.name,
    // El servidor interpreta '' como "sin límite".
    'monthlyBudget': monthlyBudget ?? '',
  };
}

final categoriesApiProvider = Provider<CrudApi<Category>>(
  (ref) => CrudApi(ref.watch(dioProvider), '/categories', Category.fromJson),
);

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  ref.watchUserId();
  final api = ref.watch(categoriesApiProvider);
  final items = await cachedFetch(
    ref,
    'categories',
    api.listJson,
    api.parseList,
  );
  return [...items]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
});
