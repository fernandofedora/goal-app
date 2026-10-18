import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../data/transaction.dart';
import 'transaction_form.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile(this.transaction, {super.key});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = transaction;
    final colors = context.appColors;
    final color =
        t.category?.color ?? (t.isIncome ? colors.income : colors.expense);
    final source = switch (t.paymentMethod) {
      PaymentMethod.card => t.card?.label,
      PaymentMethod.account => t.account?.name,
      PaymentMethod.cash => l10n.txCash,
    };
    final subtitle = [
      t.category?.name ?? l10n.txNoCategory,
      ?source,
    ].join(' · ');

    return ListTile(
      onTap: () => showTransactionSheet(context, existing: t),
      leading: CategoryAvatar(
        color: color,
        icon: t.isIncome ? Icons.south_west : Icons.north_east,
      ),
      title: Text(t.description, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: AmountText(
        t.amount,
        kind: t.isIncome ? AmountKind.income : AmountKind.expense,
        showSign: true,
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}
