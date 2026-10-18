import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/form_sheet.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/money.dart';
import '../../categories/data/category.dart';
import '../data/savings.dart';

/// Lista de metas de ahorro con su progreso.
class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(savingsPlansProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreSavings)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.savingsNew,
        onPressed: () => showFormSheet(context, const SavingsPlanForm()),
        child: const Icon(Icons.add),
      ),
      body: AsyncBody(
        value: value,
        onRetry: () => ref.invalidate(savingsPlansProvider),
        builder: (plans) {
          if (plans.isEmpty) {
            return EmptyState(
              icon: Icons.savings_outlined,
              title: l10n.savingsEmptyTitle,
              body: l10n.savingsEmptyBody,
            );
          }
          final active = plans.where((p) => !p.archived).toList();
          final archived = plans.where((p) => p.archived).toList();
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(savingsPlansProvider);
              ref.invalidate(planSummaryProvider);
              await ref.read(savingsPlansProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.gutter,
                Space.sm,
                Space.gutter,
                96,
              ),
              children: [
                for (final p in active) _PlanCard(p),
                if (archived.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: Space.lg,
                      bottom: Space.sm,
                    ),
                    child: Text(
                      l10n.savingsArchived.toUpperCase(),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  for (final p in archived)
                    Opacity(opacity: 0.6, child: _PlanCard(p)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard(this.plan);

  final SavingsPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final money = moneyFormatter(context, ref);
    final summary = ref.watch(planSummaryProvider(plan.id)).value;
    final saved = summary?.total ?? 0;
    final ratio = plan.targetAmount <= 0 ? 0.0 : saved / plan.targetAmount;

    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/more/savings/${plan.id}'),
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        plan.name,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (summary != null)
                      Text(
                        '${(ratio * 100).clamp(0, 100).round()}%',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Space.sm),
                if (summary == null)
                  const Skeleton(height: 10)
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0, 1).toDouble(),
                      minHeight: 10,
                      color: ratio >= 1
                          ? context.appColors.income
                          : theme.colorScheme.primary,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                const SizedBox(height: Space.sm),
                Text(
                  l10n.budgetSpentOf(money(saved), money(plan.targetAmount)),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Crear o editar una meta (nombre, objetivo, categoría vinculada, archivar).
class SavingsPlanForm extends ConsumerStatefulWidget {
  const SavingsPlanForm({super.key, this.existing, this.onDeleted});

  final SavingsPlan? existing;

  /// Se llama tras borrar (p. ej. para salir de la pantalla de detalle).
  final VoidCallback? onDeleted;

  @override
  ConsumerState<SavingsPlanForm> createState() => _SavingsPlanFormState();
}

class _SavingsPlanFormState extends ConsumerState<SavingsPlanForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _target = TextEditingController(
    text: widget.existing == null
        ? ''
        : amountForInput(widget.existing!.targetAmount),
  );
  late int? _categoryId = widget.existing?.linkedCategory?.id;
  late bool _archived = widget.existing?.archived ?? false;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(savingsPlansProvider);
    ref.invalidate(planSummaryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existing = widget.existing;
    final api = ref.read(savingsPlansApiProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];

    return FormSheet(
      title: existing == null ? l10n.savingsNew : l10n.savingsEdit,
      onSave: () async {
        final body = SavingsPlan.body(
          name: _name.text,
          targetAmount: parseAmount(_target.text)!,
          linkedCategoryId: _categoryId,
          archived: _archived,
        );
        existing == null
            ? await api.create(body)
            : await api.update(existing.id, body);
        _refresh();
      },
      deleteConfirm: existing == null
          ? null
          : l10n.savingsDeleteConfirm(existing.name),
      onDelete: existing == null
          ? null
          : () async {
              await api.delete(existing.id);
              _refresh();
              widget.onDeleted?.call();
            },
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.savingsName),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.validationRequired : null,
        ),
        const SizedBox(height: Space.md),
        TextFormField(
          controller: _target,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.savingsTarget),
          validator: (v) {
            final value = parseAmount(v ?? '');
            return value == null || value <= 0 ? l10n.validationAmount : null;
          },
        ),
        const SizedBox(height: Space.md),
        DropdownButtonFormField<int?>(
          initialValue: categories.any((c) => c.id == _categoryId)
              ? _categoryId
              : null,
          decoration: InputDecoration(
            labelText: l10n.savingsLinkedCategory,
            helperText: l10n.savingsLinkedHint,
            helperMaxLines: 2,
          ),
          items: [
            DropdownMenuItem(value: null, child: Text(l10n.savingsNoLink)),
            for (final c in categories)
              DropdownMenuItem(
                value: c.id,
                child: Row(
                  children: [
                    ColorDot(c.color),
                    const SizedBox(width: Space.sm),
                    Text(c.name),
                  ],
                ),
              ),
          ],
          onChanged: (v) => setState(() => _categoryId = v),
        ),
        if (existing != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.savingsArchive),
            value: _archived,
            onChanged: (v) => setState(() => _archived = v),
          ),
      ],
    );
  }
}
