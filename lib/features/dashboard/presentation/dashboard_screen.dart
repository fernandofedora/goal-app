import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/selected_month.dart';
import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../auth/presentation/session_controller.dart';
import '../../transactions/data/transaction.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../data/summary.dart';

/// Inicio: balance del mes, ingresos vs gastos, presupuesto, en qué se gastó
/// y últimos movimientos.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final month = ref.watch(selectedMonthProvider);
    final period = periodKey(month);
    final summary = ref.watch(summaryProvider(period));

    Future<void> refresh() async {
      ref.invalidate(summaryProvider(period));
      ref.invalidate(transactionsProvider);
      await ref.read(summaryProvider(period).future);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeGreeting(user?.firstName ?? '')),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(48),
          child: Align(alignment: Alignment.centerLeft, child: MonthSwitcher()),
        ),
      ),
      body: AsyncBody(
        value: summary,
        onRetry: () => ref.invalidate(summaryProvider(period)),
        loading: const _DashboardSkeleton(),
        builder: (data) => RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              Space.gutter,
              Space.sm,
              Space.gutter,
              Space.xxl,
            ),
            children: [
              _Balance(data),
              if (data.budgetAmount != null) ...[
                const SizedBox(height: Space.lg),
                _MonthlyBudgetCard(
                  spent: data.expense,
                  budget: data.budgetAmount!,
                ),
              ],
              const SizedBox(height: Space.xl),
              _SectionTitle(l10n.homeTopCategories),
              _CategoriesCard(data.categories),
              const SizedBox(height: Space.xl),
              _SectionTitle(
                l10n.homeRecent,
                action: TextButton(
                  onPressed: () => context.go('/transactions'),
                  child: Text(l10n.commonSeeAll),
                ),
              ),
              const _RecentTransactions(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance(this.data);

  final Summary data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeBalanceLabel,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Space.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AmountText(data.balance, style: theme.textTheme.displaySmall),
        ),
        const SizedBox(height: Space.lg),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.south_west,
                label: l10n.homeIncome,
                amount: data.income,
                kind: AmountKind.income,
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: _StatCard(
                icon: Icons.north_east,
                label: l10n.homeExpenses,
                amount: data.expense,
                kind: AmountKind.expense,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.amount,
    required this.kind,
  });

  final IconData icon;
  final String label;
  final double amount;
  final AmountKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final color = kind == AmountKind.income ? colors.income : colors.expense;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: Space.xs),
                Text(label, style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: Space.sm),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AmountText(
                amount,
                kind: kind,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyBudgetCard extends ConsumerWidget {
  const _MonthlyBudgetCard({required this.spent, required this.budget});

  final double spent;
  final double budget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final money = moneyFormatter(context, ref);
    final left = budget - spent;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeMonthlyBudget,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  l10n.budgetSpentOf(money(spent), money(budget)),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            BudgetBar(spent: spent, limit: budget),
            const SizedBox(height: Space.sm),
            Text(
              left >= 0
                  ? l10n.budgetLeft(money(left))
                  : l10n.budgetOver(money(-left)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: left >= 0
                    ? theme.colorScheme.onSurfaceVariant
                    : context.appColors.expense,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dona con las 5 categorías de mayor gasto (+ "otras").
class _CategoriesCard extends ConsumerWidget {
  const _CategoriesCard(this.categories);

  final List<CategorySpend> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final total = categories.fold<double>(0, (s, c) => s + c.amount);
    if (total <= 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Text(
            l10n.homeNoExpenses,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final top = categories.take(5).toList();
    final rest = total - top.fold<double>(0, (s, c) => s + c.amount);
    final slices = [
      for (final c in top)
        (
          // Etiqueta fija del servidor para gastos sin categoría.
          c.name == 'Uncategorized' ? l10n.txNoCategory : c.name,
          c.amount,
          c.color,
        ),
      if (rest > 0) ('…', rest, theme.colorScheme.outlineVariant),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 120,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 34,
                  sections: [
                    for (final (_, amount, color) in slices)
                      PieChartSectionData(
                        value: amount,
                        color: color,
                        radius: 22,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: Space.lg),
            Expanded(
              child: Column(
                children: [
                  for (final (name, amount, color) in slices)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          ColorDot(color, size: 10),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          Text(
                            '${(amount / total * 100).round()}%',
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTransactions extends ConsumerWidget {
  const _RecentTransactions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = ref.watch(monthTransactionsProvider).value;
    if (items == null) return const ListSkeleton(rows: 3);
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n.transactionsEmptyTitle,
        body: l10n.transactionsEmptyBody,
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [for (final t in items.take(5)) TransactionTile(t)],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?action,
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(Space.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(width: 120, height: 14),
          SizedBox(height: Space.sm),
          Skeleton(width: 200, height: 40),
          SizedBox(height: Space.lg),
          Row(
            children: [
              Expanded(child: Skeleton(height: 88, radius: Radii.card)),
              SizedBox(width: Space.md),
              Expanded(child: Skeleton(height: 88, radius: Radii.card)),
            ],
          ),
          SizedBox(height: Space.xl),
          Skeleton(height: 150, radius: Radii.card),
        ],
      ),
    );
  }
}
