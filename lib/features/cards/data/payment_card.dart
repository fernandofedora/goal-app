import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/cached.dart';
import '../../../core/network/crud.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';

/// Tarjeta de pago (`Card` en el servidor; renombrada para no chocar con el
/// widget `Card` de Material).
class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.name,
    required this.color,
    required this.last4,
  });

  final int id;
  final String name;
  final Color color;
  final String last4;

  String get label => '$name ••$last4';

  factory PaymentCard.fromJson(Map<String, dynamic> json) => PaymentCard(
    id: json['id'] as int,
    name: (json['name'] as String?) ?? '',
    color: parseHexColor(json['color']),
    last4: (json['last4'] as String?) ?? '',
  );

  static Map<String, dynamic> body({
    required String name,
    required Color color,
    required String last4,
  }) => {'name': name.trim(), 'color': toHexColor(color), 'last4': last4};
}

final cardsApiProvider = Provider<CrudApi<PaymentCard>>(
  (ref) => CrudApi(ref.watch(dioProvider), '/cards', PaymentCard.fromJson),
);

final cardsProvider = FutureProvider<List<PaymentCard>>((ref) {
  ref.watchUserId();
  final api = ref.watch(cardsApiProvider);
  return cachedFetch(ref, 'cards', api.listJson, api.parseList);
});
