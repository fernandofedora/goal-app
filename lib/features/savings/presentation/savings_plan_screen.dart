import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/form_sheet.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/money.dart';
import '../data/savings.dart';
import 'savings_screen.dart';

/// Detalle de una meta: progreso y aportes.
class SavingsPlanScreen extends ConsumerWidget {
  const SavingsPlanScreen({super.key, required this.planId});

  final int planId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plans = ref.watch(savingsPlansProvider);
    final plan = plans.value?.where((p) => p.id == planId).firstOrNull;
    final summary = ref.watch(planSummaryProvider(planId));

    return Scaffold(
      appBar: AppBar(
        title: Text(plan?.name ?? ''),
        actions: [
          if (plan != null)
            IconButton(
              tooltip: l10n.savingsEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showFormSheet(
                context,
                SavingsPlanForm(
                  existing: plan,
                  onDeleted: () {
                    if (context.mounted) context.pop();
                  },
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: plan == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  showFormSheet(context, _ContributionForm(planId: planId)),
              icon: const Icon(Icons.add),
              label: Text(l10n.savingsAddContribution),
            ),
      body: AsyncBody(
        value: summary,
        onRetry: () => ref.invalidate(planSummaryProvider(planId)),
        builder: (data) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(planSummaryProvider(planId));
            await ref.read(planSummaryProvider(planId).future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              Space.gutter,
              Space.sm,
              Space.gutter,
              96,
            ),
            children: [
              if (plan != null) _Progress(plan: plan, summary: data),
              const SizedBox(height: Space.xl),
              Text(
                l10n.savingsContributions,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Space.sm),
              if (data.contributions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.xl),
                  child: Text(
                    l10n.savingsNoContributions,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final c in data.contributions)
                        _ContributionTile(
                          planId: planId,
                          contribution: c,
                          categoryName: plan?.linkedCategory?.name ?? '',
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Progress extends ConsumerWidget {
  const _Progress({required this.plan, required this.summary});

  final SavingsPlan plan;
  final PlanSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final money = moneyFormatter(context, ref);
    final ratio = plan.targetAmount <= 0
        ? 0.0
        : summary.total / plan.targetAmount;
    final reached = ratio >= 1;
    final color = reached
        ? context.appColors.income
        : theme.colorScheme.primary;

    return Column(
      children: [
        const SizedBox(height: Space.lg),
        SizedBox.square(
          dimension: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: ratio.clamp(0, 1).toDouble(),
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                color: color,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
              Center(
                child: Text(
                  '${(ratio * 100).clamp(0, 999).round()}%',
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.lg),
        AmountText(summary.total, style: theme.textTheme.headlineSmall),
        Text(
          l10n.budgetSpentOf(money(summary.total), money(plan.targetAmount)),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: Space.xs),
        Text(
          reached
              ? l10n.savingsReached
              : l10n.savingsRemaining(money(summary.remaining)),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: reached ? color : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ContributionTile extends ConsumerWidget {
  const _ContributionTile({
    required this.planId,
    required this.contribution,
    required this.categoryName,
  });

  final int planId;
  final Contribution contribution;
  final String categoryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = contribution;
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(c.date);
    final subtitle = c.auto ? l10n.savingsAuto(categoryName) : c.note;

    return ListTile(
      leading: CategoryAvatar(
        color: context.appColors.income,
        icon: c.auto ? Icons.sync_alt : Icons.savings_outlined,
      ),
      title: Text(date),
      subtitle: subtitle == null || subtitle.isEmpty ? null : Text(subtitle),
      trailing: AmountText(
        c.amount,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      // Los automáticos son movimientos: se editan desde Movimientos.
      onTap: c.auto
          ? null
          : () => showFormSheet(
              context,
              _ContributionForm(planId: planId, existing: c),
            ),
    );
  }
}

class _ContributionForm extends ConsumerStatefulWidget {
  const _ContributionForm({required this.planId, this.existing});

  final int planId;
  final Contribution? existing;

  @override
  ConsumerState<_ContributionForm> createState() => _ContributionFormState();
}

class _ContributionFormState extends ConsumerState<_ContributionForm> {
  late final _amount = TextEditingController(
    text: widget.existing == null
        ? ''
        : amountForInput(widget.existing!.amount),
  );
  late final _note = TextEditingController(text: widget.existing?.note);
  late DateTime _date =
      widget.existing?.date ?? DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(planSummaryProvider(widget.planId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existing = widget.existing;
    final api = ref.read(contributionsApiProvider);
    return FormSheet(
      title: l10n.savingsAddContribution,
      onSave: () async {
        final body = Contribution.body(
          planId: widget.planId,
          amount: parseAmount(_amount.text)!,
          date: _date,
          note: _note.text,
        );
        existing == null
            ? await api.create(body)
            : await api.update(existing.id, body);
        _refresh();
      },
      deleteConfirm: existing == null
          ? null
          : l10n.savingsContributionDeleteConfirm,
      onDelete: existing == null
          ? null
          : () async {
              await api.delete(existing.id);
              _refresh();
            },
      children: [
        TextFormField(
          controller: _amount,
          autofocus: existing == null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.budgetsAmount),
          validator: (v) {
            final value = parseAmount(v ?? '');
            return value == null || value <= 0 ? l10n.validationAmount : null;
          },
        ),
        const SizedBox(height: Space.md),
        DateField(
          label: l10n.txDate,
          value: _date,
          onChanged: (d) => setState(() => _date = d),
        ),
        const SizedBox(height: Space.md),
        TextFormField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.savingsNote,
            helperText: l10n.commonOptional,
          ),
        ),
      ],
    );
  }
}
