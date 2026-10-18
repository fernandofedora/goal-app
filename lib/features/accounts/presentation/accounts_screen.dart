import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/form_sheet.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/money.dart';
import '../../transactions/data/refresh.dart';
import '../data/account.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(accountsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreAccounts)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.accountNew,
        onPressed: () => showFormSheet(context, const _AccountForm()),
        child: const Icon(Icons.add),
      ),
      body: AsyncBody(
        value: value,
        onRetry: () => ref.invalidate(accountsProvider),
        builder: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.account_balance_outlined,
              title: l10n.accountsEmpty,
            );
          }
          return ListView(
            padding: const EdgeInsets.only(top: Space.sm, bottom: 96),
            children: [
              for (final a in items)
                ListTile(
                  leading: CategoryAvatar(
                    color: a.color,
                    icon: Icons.account_balance_outlined,
                  ),
                  title: Text(a.name),
                  subtitle: Text(
                    [
                      l10n.accountInitialBalance,
                      if (a.isExcludedFromTotals) l10n.accountExcludedBadge,
                    ].join(' · '),
                  ),
                  trailing: AmountText(a.initialBalance),
                  onTap: () =>
                      showFormSheet(context, _AccountForm(existing: a)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({this.existing});

  final Account? existing;

  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _balance = TextEditingController(
    text: widget.existing == null
        ? ''
        : amountForInput(widget.existing!.initialBalance),
  );
  late Color _color = widget.existing?.color ?? pickerColors[6];
  late bool _excluded = widget.existing?.isExcludedFromTotals ?? false;

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(accountsProvider);
    // Excluir/incluir una cuenta cambia el historial y los totales.
    ref.refreshFinanceData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existing = widget.existing;
    final api = ref.read(accountsApiProvider);
    return FormSheet(
      title: existing == null ? l10n.accountNew : l10n.accountEdit,
      onSave: () async {
        final body = Account.body(
          name: _name.text,
          color: _color,
          initialBalance: parseAmount(_balance.text) ?? 0,
          isExcludedFromTotals: _excluded,
        );
        existing == null
            ? await api.create(body)
            : await api.update(existing.id, body);
        _refresh();
      },
      deleteConfirm: existing == null
          ? null
          : l10n.accountDeleteConfirm(existing.name),
      onDelete: existing == null
          ? null
          : () async {
              await api.delete(existing.id);
              _refresh();
            },
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.accountName),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.validationRequired : null,
        ),
        const SizedBox(height: Space.md),
        TextFormField(
          controller: _balance,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(labelText: l10n.accountInitialBalance),
          validator: (v) => (v ?? '').trim().isEmpty || parseAmount(v!) != null
              ? null
              : l10n.validationAmount,
        ),
        FieldLabel(l10n.categoryColor),
        ColorPickerRow(
          selected: _color,
          onChanged: (c) => setState(() => _color = c),
        ),
        const SizedBox(height: Space.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.accountExcluded),
          subtitle: Text(l10n.accountExcludedHint),
          value: _excluded,
          onChanged: (v) => setState(() => _excluded = v),
        ),
      ],
    );
  }
}
