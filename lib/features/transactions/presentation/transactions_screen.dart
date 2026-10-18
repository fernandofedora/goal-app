import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../categories/data/category.dart';
import '../data/refresh.dart';
import '../data/transaction.dart';
import 'transaction_tile.dart';

enum _Filter { all, expenses, income }

/// Movimientos del mes, agrupados por día. Deslizar para borrar (con
/// deshacer), tocar para editar.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  _Filter _filter = _Filter.all;

  Future<void> _refresh() async {
    ref.invalidate(transactionsProvider);
    await ref.read(transactionsProvider.future);
  }

  Future<void> _deleteWithUndo(Transaction t) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final api = ref.read(transactionsApiProvider);
    try {
      await api.delete(t.id);
      ref.refreshFinanceData();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.txDeleted),
            action: SnackBarAction(
              label: l10n.commonUndo,
              onPressed: () async {
                // Se vuelve a crear (con un id nuevo) con los mismos datos.
                await api.create(
                  transactionBody(
                    type: t.type,
                    description: t.description,
                    amount: t.amount,
                    date: t.date,
                    method: t.paymentMethod,
                    categoryId: t.category?.id,
                    cardId: t.card?.id,
                    accountId: t.account?.id,
                  ),
                );
                ref.refreshFinanceData();
              },
            ),
          ),
        );
    } catch (e) {
      ref.refreshFinanceData();
      if (mounted) showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(monthTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navTransactions),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(
            children: [
              const MonthSwitcher(),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.gutter,
                  vertical: Space.xs,
                ),
                child: Row(
                  children: [
                    for (final (f, label) in [
                      (_Filter.all, l10n.txFilterAll),
                      (_Filter.expenses, l10n.txFilterExpenses),
                      (_Filter.income, l10n.txFilterIncome),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: Space.sm),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: AsyncBody(
        value: value,
        onRetry: () => ref.invalidate(transactionsProvider),
        builder: (items) {
          final filtered = switch (_filter) {
            _Filter.all => items,
            _Filter.expenses => items.where((t) => t.type == TxType.expense),
            _Filter.income => items.where((t) => t.type == TxType.income),
          }.toList();

          if (filtered.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: [
                  const SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: items.isEmpty
                        ? l10n.transactionsEmptyTitle
                        : l10n.txEmptyFiltered,
                    body: items.isEmpty ? l10n.transactionsEmptyBody : null,
                  ),
                ],
              ),
            );
          }

          final groups = _groupByDay(filtered);
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: Space.xxl),
              itemCount: groups.length,
              itemBuilder: (context, i) {
                final (day, txs) = groups[i];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DayHeader(day: day, transactions: txs),
                    for (final t in txs)
                      Dismissible(
                        key: ValueKey(t.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Theme.of(context).colorScheme.errorContainer,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: Space.xl),
                          child: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                        ),
                        onDismissed: (_) => _deleteWithUndo(t),
                        child: TransactionTile(t),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  static List<(DateTime, List<Transaction>)> _groupByDay(
    List<Transaction> items,
  ) {
    final groups = <(DateTime, List<Transaction>)>[];
    for (final t in items) {
      if (groups.isNotEmpty && groups.last.$1 == t.date) {
        groups.last.$2.add(t);
      } else {
        groups.add((t.date, [t]));
      }
    }
    return groups;
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.transactions});

  final DateTime day;
  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    final label = diff == 0
        ? l10n.commonToday
        : diff == 1
        ? l10n.commonYesterday
        : DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag())
              .format(day);
    final net = transactions.fold<double>(
      0,
      (sum, t) => sum + (t.isIncome ? t.amount : -t.amount),
    );
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      letterSpacing: 0.6,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.gutter,
        Space.lg,
        Space.gutter,
        Space.xs,
      ),
      child: Row(
        children: [
          Expanded(child: Text(label.toUpperCase(), style: style)),
          AmountText(net, showSign: true, style: style),
        ],
      ),
    );
  }
}
