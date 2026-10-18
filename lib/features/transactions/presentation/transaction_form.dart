import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/currencies.dart';
import '../../accounts/data/account.dart';
import '../../cards/data/payment_card.dart';
import '../../categories/data/category.dart';
import '../data/refresh.dart';
import '../data/transaction.dart';

/// Abre el registro rápido (nuevo) o la edición de un movimiento.
Future<void> showTransactionSheet(
  BuildContext context, {
  Transaction? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TransactionForm(existing: existing),
  );
}

/// Formulario pensado para registrar un gasto en pocos segundos:
/// monto grande con teclado propio, categorías como chips (las más usadas
/// primero), método de pago y fecha (hoy por defecto).
class TransactionForm extends ConsumerStatefulWidget {
  const TransactionForm({super.key, this.existing});

  final Transaction? existing;

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  late TxType _type;
  late String _amount; // dígitos con '.' como separador interno
  late final TextEditingController _description;
  int? _categoryId;
  late PaymentMethod _method;
  int? _cardId;
  int? _accountId;
  late DateTime _date;
  bool _saving = false;

  /// Error visible dentro de la hoja (un snackbar quedaría detrás).
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    final now = DateTime.now();
    _type = t?.type ?? TxType.expense;
    _amount = t == null ? '' : _initialAmount(t.amount);
    _description = TextEditingController(text: t?.description ?? '');
    _categoryId = t?.category?.id;
    _method = t?.paymentMethod ?? PaymentMethod.cash;
    _cardId = t?.card?.id;
    _accountId = t?.account?.id;
    _date = t?.date ?? DateTime(now.year, now.month, now.day);
  }

  static String _initialAmount(double v) {
    final s = v.toStringAsFixed(2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  // ── Teclado ──────────────────────────────────────────────────────────────

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      _error = null;
      if (key == '⌫') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
        return;
      }
      if (key == '.') {
        if (!_amount.contains('.')) {
          _amount = _amount.isEmpty ? '0.' : '$_amount.';
        }
        return;
      }
      final parts = _amount.split('.');
      if (parts.length == 2 && parts[1].length >= 2) return; // máx. 2 decimales
      if (parts.length == 1 && parts[0].length >= 9) return;
      _amount = _amount == '0' ? key : '$_amount$key';
    });
  }

  String _displayAmount(String locale, String symbol) {
    final format = NumberFormat.decimalPattern(locale);
    final sep = format.symbols.DECIMAL_SEP;
    if (_amount.isEmpty) return '${symbol}0';
    final parts = _amount.split('.');
    final integer = format.format(int.tryParse(parts[0]) ?? 0);
    return parts.length == 2
        ? '$symbol$integer$sep${parts[1]}'
        : '$symbol$integer';
  }

  // ── Guardar / borrar ─────────────────────────────────────────────────────

  void _setType(TxType type) {
    setState(() {
      _type = type;
      final cats = ref.read(categoriesProvider).value ?? const [];
      final current = cats.where((c) => c.id == _categoryId).firstOrNull;
      if (current != null && current.type != type) _categoryId = null;
      if (type == TxType.income && _method == PaymentMethod.card) {
        _method = PaymentMethod.cash;
        _cardId = null;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final amount = double.tryParse(_amount) ?? 0;
    if (amount <= 0) return setState(() => _error = l10n.validationAmount);
    if ((_method == PaymentMethod.card && _cardId == null) ||
        (_method == PaymentMethod.account && _accountId == null)) {
      return setState(() => _error = l10n.txSelectSource);
    }

    // La descripción es obligatoria en el servidor: si queda vacía se usa el
    // nombre de la categoría (o el tipo).
    final categories = ref.read(categoriesProvider).value ?? const [];
    final category = categories.where((c) => c.id == _categoryId).firstOrNull;
    final description = _description.text.trim().isNotEmpty
        ? _description.text.trim()
        : category?.name ??
              (_type == TxType.income ? l10n.txIncome : l10n.txExpense);

    final body = transactionBody(
      type: _type,
      description: description,
      amount: amount,
      date: _date,
      method: _method,
      categoryId: _categoryId,
      cardId: _cardId,
      accountId: _accountId,
    );

    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final api = ref.read(transactionsApiProvider);
      if (_isEdit) {
        await api.update(widget.existing!.id, body);
      } else {
        await api.create(body);
      }
      ref.refreshFinanceData();
      if (!mounted) return;
      Navigator.pop(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.txSaved)));
    } catch (e) {
      if (mounted) setState(() => _error = describeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    if (!await confirmDelete(context, l10n.txDeleteConfirm)) return;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(transactionsApiProvider).delete(widget.existing!.id);
      ref.refreshFinanceData();
      if (!mounted) return;
      Navigator.pop(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.txDeleted)));
    } catch (e) {
      if (mounted) setState(() => _error = describeError(context, e));
    }
  }

  // ── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final symbol = currencyFor(
      ref.watch(settingsProvider.select((s) => s.currencyCode)),
    ).symbol;
    final amountColor = _type == TxType.income ? colors.income : colors.expense;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.88,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<TxType>(
                      segments: [
                        ButtonSegment(
                          value: TxType.expense,
                          label: Text(l10n.txExpense),
                        ),
                        ButtonSegment(
                          value: TxType.income,
                          label: Text(l10n.txIncome),
                        ),
                      ],
                      selected: {_type},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => _setType(s.first),
                    ),
                  ),
                  if (_isEdit)
                    IconButton(
                      tooltip: l10n.commonDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        color: theme.colorScheme.error,
                      ),
                      onPressed: _delete,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.lg),
              child: FittedBox(
                child: Text(
                  _displayAmount(locale, symbol),
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: _amount.isEmpty
                        ? theme.colorScheme.onSurfaceVariant
                        : amountColor,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                children: [
                  _CategoryChips(
                    type: _type,
                    selected: _categoryId,
                    onSelected: (id) => setState(() => _categoryId = id),
                  ),
                  const SizedBox(height: Space.md),
                  _SourceChips(
                    type: _type,
                    method: _method,
                    cardId: _cardId,
                    accountId: _accountId,
                    onChanged: (method, cardId, accountId) => setState(() {
                      _error = null;
                      _method = method;
                      _cardId = cardId;
                      _accountId = accountId;
                    }),
                  ),
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.event_outlined, size: 18),
                        label: Text(_dateLabel(context, _date)),
                        onPressed: _pickDate,
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: TextField(
                          controller: _description,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: l10n.txDescriptionHint,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _Keypad(
              decimalSeparator: NumberFormat.decimalPattern(locale)
                  .symbols
                  .DECIMAL_SEP,
              onKey: _press,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.gutter,
                Space.sm,
                Space.gutter,
                Space.lg,
              ),
              child: PrimaryButton(
                label: l10n.commonSave,
                loading: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _dateLabel(BuildContext context, DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(DateTime(date.year, date.month, date.day));
  if (diff.inDays == 0) return context.l10n.commonToday;
  if (diff.inDays == 1) return context.l10n.commonYesterday;
  return DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag())
      .format(date);
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({
    required this.type,
    required this.selected,
    required this.onSelected,
  });

  final TxType type;
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(categoryUsageProvider);
    final all = ref.watch(categoriesProvider).value ?? const <Category>[];
    final items = all.where((c) => c.type == type).toList()
      ..sort((a, b) => (usage[b.id] ?? 0).compareTo(usage[a.id] ?? 0));
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        for (final c in items)
          ChoiceChip(
            avatar: ColorDot(c.color),
            label: Text(c.name),
            selected: selected == c.id,
            onSelected: (on) => onSelected(on ? c.id : null),
          ),
      ],
    );
  }
}

class _SourceChips extends ConsumerWidget {
  const _SourceChips({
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

class _Keypad extends StatelessWidget {
  const _Keypad({required this.decimalSeparator, required this.onKey});

  final String decimalSeparator;
  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '⌫'],
    ];
    final style = Theme.of(context).textTheme.headlineSmall;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm),
      child: Column(
        children: [
          for (final row in rows)
            Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Radii.input),
                      onTap: () => onKey(key),
                      child: SizedBox(
                        height: 56,
                        child: Center(
                          child: key == '⌫'
                              ? const Icon(Icons.backspace_outlined)
                              : Text(
                                  key == '.' ? decimalSeparator : key,
                                  style: style,
                                ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
