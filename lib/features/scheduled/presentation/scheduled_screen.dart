import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/form_sheet.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/data/category.dart';
import '../../transactions/data/refresh.dart';
import '../../transactions/data/transaction.dart';
import '../../transactions/presentation/source_picker.dart';
import '../data/scheduled_payment.dart';

String periodLabel(AppLocalizations l10n, RepeatPeriod p) => switch (p) {
  RepeatPeriod.daily => l10n.periodDaily,
  RepeatPeriod.weekly => l10n.periodWeekly,
  RepeatPeriod.biWeekly => l10n.periodBiWeekly,
  RepeatPeriod.monthly => l10n.periodMonthly,
  RepeatPeriod.quarterly => l10n.periodQuarterly,
  RepeatPeriod.yearly => l10n.periodYearly,
};

class ScheduledScreen extends ConsumerWidget {
  const ScheduledScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(scheduledPaymentsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreScheduled)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.scheduledNew,
        onPressed: () => showFormSheet(context, const _ScheduledForm()),
        child: const Icon(Icons.add),
      ),
      body: AsyncBody(
        value: value,
        onRetry: () => ref.invalidate(scheduledPaymentsProvider),
        builder: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.event_repeat_outlined,
              title: l10n.scheduledEmptyTitle,
              body: l10n.scheduledEmptyBody,
            );
          }
          final money = moneyFormatter(context, ref);
          final monthly = items
              .where((p) => p.active && p.type == TxType.expense)
              .fold<double>(0, (s, p) => s + p.amount * p.period.perMonth);
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(scheduledPaymentsProvider);
              await ref.read(scheduledPaymentsProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                if (monthly > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.gutter,
                      Space.sm,
                      Space.gutter,
                      Space.sm,
                    ),
                    child: Text(
                      l10n.scheduledMonthlyEstimate(money(monthly)),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final p in items) _ScheduledTile(p),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ScheduledTile extends ConsumerStatefulWidget {
  const _ScheduledTile(this.payment);

  final ScheduledPayment payment;

  @override
  ConsumerState<_ScheduledTile> createState() => _ScheduledTileState();
}

class _ScheduledTileState extends ConsumerState<_ScheduledTile> {
  bool _busy = false;

  Future<void> _toggle(bool active) async {
    setState(() => _busy = true);
    try {
      await ref.read(scheduledStatusProvider)(widget.payment.id, active);
      ref.invalidate(scheduledPaymentsProvider);
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = widget.payment;
    final colors = context.appColors;
    final isIncome = p.type == TxType.income;
    final date = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(p.nextDueDate);
    final subtitle = [
      periodLabel(l10n, p.period),
      p.active ? l10n.scheduledNext(date) : l10n.scheduledPaused,
    ].join(' · ');

    return Opacity(
      opacity: p.active ? 1 : 0.6,
      child: ListTile(
        onTap: () => showFormSheet(context, _ScheduledForm(existing: p)),
        leading: CategoryAvatar(
          color:
              p.category?.color ?? (isIncome ? colors.income : colors.expense),
          icon: isIncome ? Icons.south_west : Icons.north_east,
        ),
        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmountText(
              p.amount,
              kind: isIncome ? AmountKind.income : AmountKind.expense,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Switch(value: p.active, onChanged: _busy ? null : _toggle),
          ],
        ),
      ),
    );
  }
}

class _ScheduledForm extends ConsumerStatefulWidget {
  const _ScheduledForm({this.existing});

  final ScheduledPayment? existing;

  @override
  ConsumerState<_ScheduledForm> createState() => _ScheduledFormState();
}

class _ScheduledFormState extends ConsumerState<_ScheduledForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _amount = TextEditingController(
    text: widget.existing == null
        ? ''
        : amountForInput(widget.existing!.amount),
  );
  late final _day = TextEditingController(
    text: widget.existing?.specificDay?.toString() ?? '',
  );
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late TxType _type = widget.existing?.type ?? TxType.expense;
  late int? _categoryId = widget.existing?.category?.id;
  late RepeatPeriod _period = widget.existing?.period ?? RepeatPeriod.monthly;
  late PaymentMethod _method =
      widget.existing?.paymentMethod ?? PaymentMethod.cash;
  late int? _cardId = widget.existing?.card?.id;
  late int? _accountId = widget.existing?.account?.id;
  late DateTime _start =
      widget.existing?.startDate ?? DateUtils.dateOnly(DateTime.now());
  late DateTime _end =
      widget.existing?.endDate ??
      DateTime(_start.year + 1, _start.month, _start.day);

  @override
  void dispose() {
    for (final c in [_name, _amount, _day, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(scheduledPaymentsProvider);
    // El servidor puede crear movimientos al momento si la fecha ya pasó.
    ref.refreshFinanceData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existing = widget.existing;
    final api = ref.read(scheduledApiProvider);
    final categories =
        (ref.watch(categoriesProvider).value ?? const <Category>[])
            .where((c) => c.type == _type)
            .toList();

    return FormSheet(
      title: existing == null ? l10n.scheduledNew : l10n.scheduledEdit,
      onSave: () async {
        if (_categoryId == null) {
          throw UserFacingException(l10n.scheduledCategoryRequired);
        }
        if (!_end.isAfter(_start)) {
          throw UserFacingException(l10n.scheduledEndBeforeStart);
        }
        if ((_method == PaymentMethod.card && _cardId == null) ||
            (_method == PaymentMethod.account && _accountId == null)) {
          throw UserFacingException(l10n.txSelectSource);
        }
        final body = ScheduledPayment.body(
          name: _name.text,
          type: _type,
          amount: parseAmount(_amount.text)!,
          period: _period,
          categoryId: _categoryId!,
          method: _method,
          cardId: _cardId,
          accountId: _accountId,
          startDate: _start,
          endDate: _end,
          specificDay: int.tryParse(_day.text.trim()),
          description: _description.text,
        );
        existing == null
            ? await api.create(body)
            : await api.update(existing.id, body);
        _refresh();
      },
      deleteConfirm: existing == null
          ? null
          : l10n.scheduledDeleteConfirm(existing.name),
      onDelete: existing == null
          ? null
          : () async {
              await api.delete(existing.id);
              _refresh();
            },
      children: [
        SegmentedButton<TxType>(
          segments: [
            ButtonSegment(value: TxType.expense, label: Text(l10n.txExpense)),
            ButtonSegment(value: TxType.income, label: Text(l10n.txIncome)),
          ],
          selected: {_type},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() {
            _type = s.first;
            _categoryId = null;
            if (_type == TxType.income && _method == PaymentMethod.card) {
              _method = PaymentMethod.cash;
              _cardId = null;
            }
          }),
        ),
        const SizedBox(height: Space.lg),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.scheduledName),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.validationRequired : null,
        ),
        const SizedBox(height: Space.md),
        TextFormField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.budgetsAmount),
          validator: (v) {
            final value = parseAmount(v ?? '');
            return value == null || value <= 0 ? l10n.validationAmount : null;
          },
        ),
        const SizedBox(height: Space.md),
        DropdownButtonFormField<int>(
          key: ValueKey(_type),
          initialValue: categories.any((c) => c.id == _categoryId)
              ? _categoryId
              : null,
          decoration: InputDecoration(labelText: l10n.txCategory),
          items: [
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
          validator: (v) => v == null ? l10n.scheduledCategoryRequired : null,
          onChanged: (v) => setState(() => _categoryId = v),
        ),
        const SizedBox(height: Space.lg),
        SourcePicker(
          type: _type,
          method: _method,
          cardId: _cardId,
          accountId: _accountId,
          onChanged: (method, cardId, accountId) => setState(() {
            _method = method;
            _cardId = cardId;
            _accountId = accountId;
          }),
        ),
        const SizedBox(height: Space.lg),
        DropdownButtonFormField<RepeatPeriod>(
          initialValue: _period,
          decoration: InputDecoration(labelText: l10n.scheduledPeriod),
          items: [
            for (final p in RepeatPeriod.values)
              DropdownMenuItem(value: p, child: Text(periodLabel(l10n, p))),
          ],
          onChanged: (v) => setState(() => _period = v ?? _period),
        ),
        const SizedBox(height: Space.md),
        Row(
          children: [
            Expanded(
              child: DateField(
                label: l10n.scheduledStart,
                value: _start,
                onChanged: (d) => setState(() => _start = d),
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: DateField(
                label: l10n.scheduledEnd,
                value: _end,
                onChanged: (d) => setState(() => _end = d),
              ),
            ),
          ],
        ),
        if (_period == RepeatPeriod.monthly ||
            _period == RepeatPeriod.quarterly ||
            _period == RepeatPeriod.yearly) ...[
          const SizedBox(height: Space.md),
          TextFormField(
            controller: _day,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.scheduledSpecificDay,
              helperText: l10n.commonOptional,
            ),
            validator: (v) {
              final text = (v ?? '').trim();
              if (text.isEmpty) return null;
              final day = int.tryParse(text);
              return day == null || day < 1 || day > 31
                  ? l10n.scheduledDayInvalid
                  : null;
            },
          ),
        ],
        const SizedBox(height: Space.md),
        TextFormField(
          controller: _description,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.txDescription,
            helperText: l10n.commonOptional,
          ),
        ),
      ],
    );
  }
}
