import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/form_sheet.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/money.dart';
import '../../dashboard/data/summary.dart';
import '../../transactions/data/transaction.dart';
import '../data/category.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreCategories)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.categoryNew,
        onPressed: () => showFormSheet(context, const _CategoryForm()),
        child: const Icon(Icons.add),
      ),
      body: AsyncBody(
        value: value,
        onRetry: () => ref.invalidate(categoriesProvider),
        builder: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.category_outlined,
              title: l10n.categoriesEmpty,
            );
          }
          final money = moneyFormatter(context, ref);
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final (type, title) in [
                (TxType.expense, l10n.txFilterExpenses),
                (TxType.income, l10n.txFilterIncome),
              ]) ...[
                SectionHeader(title),
                for (final c in items.where((c) => c.type == type))
                  ListTile(
                    leading: ColorDot(c.color, size: 16),
                    title: Text(c.name),
                    subtitle: c.monthlyBudget == null
                        ? null
                        : Text(
                            '${l10n.categoryMonthlyLimit}: ${money(c.monthlyBudget!)}',
                          ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        showFormSheet(context, _CategoryForm(existing: c)),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({this.existing});

  final Category? existing;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _limit = TextEditingController(
    text: widget.existing?.monthlyBudget == null
        ? ''
        : amountForInput(widget.existing!.monthlyBudget!),
  );
  late TxType _type = widget.existing?.type ?? TxType.expense;
  late Color _color = widget.existing?.color ?? pickerColors.first;

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(categoriesProvider);
    // Los movimientos y el resumen incluyen nombre y color de la categoría.
    ref.invalidate(transactionsProvider);
    ref.invalidate(summaryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existing = widget.existing;
    final api = ref.read(categoriesApiProvider);
    return FormSheet(
      title: existing == null ? l10n.categoryNew : l10n.categoryEdit,
      onSave: () async {
        final body = Category.body(
          name: _name.text,
          color: _color,
          type: _type,
          monthlyBudget: _type == TxType.expense
              ? parseAmount(_limit.text)
              : null,
        );
        existing == null
            ? await api.create(body)
            : await api.update(existing.id, body);
        _refresh();
      },
      deleteConfirm: existing == null
          ? null
          : l10n.categoryDeleteConfirm(existing.name),
      onDelete: existing == null
          ? null
          : () async {
              await api.delete(existing.id);
              _refresh();
            },
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.categoryName),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.validationRequired : null,
        ),
        FieldLabel(l10n.categoryType),
        SegmentedButton<TxType>(
          segments: [
            ButtonSegment(value: TxType.expense, label: Text(l10n.txExpense)),
            ButtonSegment(value: TxType.income, label: Text(l10n.txIncome)),
          ],
          selected: {_type},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _type = s.first),
        ),
        FieldLabel(l10n.categoryColor),
        ColorPickerRow(
          selected: _color,
          onChanged: (c) => setState(() => _color = c),
        ),
        if (_type == TxType.expense) ...[
          const SizedBox(height: Space.lg),
          TextFormField(
            controller: _limit,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.categoryMonthlyLimit,
              helperText: l10n.commonOptional,
            ),
            validator: (v) {
              if ((v ?? '').trim().isEmpty) return null;
              final value = parseAmount(v!);
              return value == null || value <= 0 ? l10n.validationAmount : null;
            },
          ),
        ],
      ],
    );
  }
}
