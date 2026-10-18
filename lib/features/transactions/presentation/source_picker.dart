import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/ui/l10n.dart';
import '../../accounts/data/account.dart';
import '../../cards/data/payment_card.dart';
import '../../categories/data/category.dart';
import '../data/transaction.dart';

/// Efectivo, tarjetas (solo gastos) o cuentas, como chips.
class SourcePicker extends ConsumerWidget {
  const SourcePicker({
    super.key,
    required this.type,
    required this.method,
    required this.cardId,
    required this.accountId,
    required this.onChanged,
  });

  final TxType type;
  final PaymentMethod method;
  final int? cardId;
  final int? accountId;
  final void Function(PaymentMethod, int?, int?) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cards = type == TxType.expense
        ? ref.watch(cardsProvider).value ?? const <PaymentCard>[]
        : const <PaymentCard>[];
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          type == TxType.expense ? l10n.txPaidWith : l10n.txReceivedIn,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            ChoiceChip(
              avatar: const Icon(Icons.payments_outlined, size: 18),
              label: Text(l10n.txCash),
              selected: method == PaymentMethod.cash,
              onSelected: (_) => onChanged(PaymentMethod.cash, null, null),
            ),
            for (final c in cards)
              ChoiceChip(
                avatar: Icon(Icons.credit_card, size: 18, color: c.color),
                label: Text(c.label),
                selected: method == PaymentMethod.card && cardId == c.id,
                onSelected: (_) => onChanged(PaymentMethod.card, c.id, null),
              ),
            for (final a in accounts)
              ChoiceChip(
                avatar: Icon(
                  Icons.account_balance_outlined,
                  size: 18,
                  color: a.color,
                ),
                label: Text(a.name),
                selected: method == PaymentMethod.account && accountId == a.id,
                onSelected: (_) => onChanged(PaymentMethod.account, null, a.id),
              ),
          ],
        ),
      ],
    );
  }
}
