import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/selected_month.dart';
import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../categories/data/category.dart';
import '../../dashboard/data/summary.dart';
import '../data/budget.dart';

/// Presupuesto total del mes + límites mensuales por categoría.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = ref.watch(selectedMonthProvider);
    final summary = ref.watch(summaryProvider(periodKey(month)));
    final budgets = ref.watch(budgetsProvider);
    final categories = ref.watch(categoriesProvider);

    // Las tres fuentes juntas: si alguna falla se muestra el error.
    final combined = switch ((summary, budgets, categories)) {
      (
        AsyncData(value: final s),
        AsyncData(value: final b),
        AsyncData(value: final c),
      ) =>
        AsyncValue.data((s, b, c)),
      (AsyncError(:final error, :final stackTrace), _, _) ||
      (_, AsyncError(:final error, :final stackTrace), _) ||
      (
        _,
        _,
        AsyncError(:final error, :final stackTrace),
      ) => AsyncValue<(Summary, List<Budget>, List<Category>)>.error(
        error,
        stackTrace,
      ),
      _ => const AsyncValue<(Summary, List<Budget>, List<Category>)>.loading(),
    };

    void retry() {
      ref.invalidate(summaryProvider);
      ref.invalidate(budgetsProvider);
      ref.invalidate(categoriesProvider);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navBudgets),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(48),
          child: Align(alignment: Alignment.centerLeft, child: MonthSwitcher()),
        ),
      ),
      body: AsyncBody(
        value: combined,
        onRetry: retry,
        builder: (data) {
          final (summary, budgets, categories) = data;
          final monthly = budgets
              .where((b) => b.month == month.month && b.year == month.year)
              .firstOrNull;
          final spentByName = {
            for (final c in summary.categories) c.name: c.amount,
          };
          final limited = categories
              .where((c) => c.type == TxType.expense && c.monthlyBudget != null)
              .toList();

          return RefreshIndicator(
            onRefresh: () async {
              retry();
              await ref.read(budgetsProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.gutter,
                Space.sm,
                Space.gutter,
                Space.xxl,
              ),
              children: [
                _MonthlyCard(
                  month: month,
                  budget: monthly,
                  spent: summary.expense,
                ),
                const SizedBox(height: Space.xl),
                Text(
                  l10n.budgetsByCategory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: Space.sm),
                if (limited.isEmpty)
                  EmptyState(
                    icon: Icons.donut_large_outlined,
                    title: l10n.budgetsCategoryEmpty,
                    action: OutlinedButton(
                      onPressed: () => context.push('/more/categories'),
                      child: Text(l10n.budgetsManageCategories),
                    ),
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.sm),
                      child: Column(
                        children: [
                          for (final c in limited)
                            _CategoryBudgetRow(
                              category: c,
                              spent: spentByName[c.name] ?? 0,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MonthlyCard extends ConsumerWidget {
  const _MonthlyCard({
    required this.month,
    required this.budget,
    required this.spent,
  });

  final DateTime month;
  final Budget? budget;
  final double spent;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final amount = await showAmountDialog(
      context,
      title: l10n.budgetsMonthlyTitle,
      initial: budget?.amount,
    );
    if (amount == null || !context.mounted) return;
    final api = ref.read(budgetsApiProvider);
    try {
      if (budget == null) {
        await api.create(Budget.body(month, amount));
      } else {
        await api.update(budget!.id, Budget.body(month, amount));
      }
      ref.invalidate(budgetsProvider);
      ref.invalidate(summaryProvider);
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, e);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    if (!await confirmDelete(context, context.l10n.budgetsDeleteConfirm)) {
      return;
    }
    try {
      await ref.read(budgetsApiProvider).delete(budget!.id);
      ref.invalidate(budgetsProvider);
      ref.invalidate(summaryProvider);
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final money = moneyFormatter(context, ref);

    if (budget == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.budgetsMonthlyTitle, style: theme.textTheme.titleSmall),
              const SizedBox(height: Space.xs),
              Text(
                l10n.budgetsNoMonthly,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              OutlinedButton.icon(
                onPressed: () => _edit(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.budgetsSet),
              ),
            ],
          ),
        ),
      );
    }

    final total = budget!.amount;
    final left = total - spent;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.sm,
          Space.xs,
          Space.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.budgetsMonthlyTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(context, ref),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, ref),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AmountText(spent, style: theme.textTheme.headlineSmall),
                  Text(
                    l10n.budgetSpentOf(money(spent), money(total)),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: Space.md),
                  BudgetBar(spent: spent, limit: total),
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
          ],
        ),
      ),
    );
  }
}

class _CategoryBudgetRow extends ConsumerWidget {
  const _CategoryBudgetRow({required this.category, required this.spent});

  final Category category;
  final double spent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final money = moneyFormatter(context, ref);
    final limit = category.monthlyBudget!;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ColorDot(category.color),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(category.name, style: theme.textTheme.bodyLarge),
              ),
              Text(
                context.l10n.budgetSpentOf(money(spent), money(limit)),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          BudgetBar(spent: spent, limit: limit),
        ],
      ),
    );
  }
}
