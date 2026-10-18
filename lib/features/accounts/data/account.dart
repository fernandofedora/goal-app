import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/cached.dart';
import '../../../core/network/crud.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';

/// Cuenta bancaria. Las marcadas como `isExcludedFromTotals` ("no integrar")
/// no cuentan en el inicio ni aparecen en el historial general.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.color,
    required this.initialBalance,
    required this.isExcludedFromTotals,
  });

  final int id;
  final String name;
  final Color color;
  final double initialBalance;
  final bool isExcludedFromTotals;

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'] as int,
    name: (json['name'] as String?) ?? '',
    color: parseHexColor(json['color']),
    initialBalance: toDouble(json['initialBalance']),
    isExcludedFromTotals: json['isExcludedFromTotals'] == true,
  );

  static Map<String, dynamic> body({
    required String name,
    required Color color,
    required double initialBalance,
    required bool isExcludedFromTotals,
  }) => {
    'name': name.trim(),
    'color': toHexColor(color),
    'initialBalance': initialBalance,
    'isExcludedFromTotals': isExcludedFromTotals,
  };
}

final accountsApiProvider = Provider<CrudApi<Account>>(
  (ref) => CrudApi(ref.watch(dioProvider), '/accounts', Account.fromJson),
);

final accountsProvider = FutureProvider<List<Account>>((ref) {
  ref.watchUserId();
  final api = ref.watch(accountsApiProvider);
  return cachedFetch(ref, 'accounts', api.listJson, api.parseList);
});
