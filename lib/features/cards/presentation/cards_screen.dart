import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/form_sheet.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../transactions/data/transaction.dart';
import '../data/payment_card.dart';

class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(cardsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreCards)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.cardNew,
        onPressed: () => showFormSheet(context, const _CardForm()),
        child: const Icon(Icons.add),
      ),
      body: AsyncBody(
        value: value,
        onRetry: () => ref.invalidate(cardsProvider),
        builder: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.credit_card_outlined,
              title: l10n.cardsEmpty,
            );
          }
          return ListView(
            padding: const EdgeInsets.only(top: Space.sm, bottom: 96),
            children: [
              for (final c in items)
                ListTile(
                  leading: CategoryAvatar(
                    color: c.color,
                    icon: Icons.credit_card,
                  ),
                  title: Text(c.name),
                  subtitle: Text('•••• ${c.last4}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showFormSheet(context, _CardForm(existing: c)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CardForm extends ConsumerStatefulWidget {
  const _CardForm({this.existing});

  final PaymentCard? existing;

  @override
  ConsumerState<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends ConsumerState<_CardForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _last4 = TextEditingController(text: widget.existing?.last4);
  late Color _color = widget.existing?.color ?? pickerColors[3];

  @override
  void dispose() {
    _name.dispose();
    _last4.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(cardsProvider);
    ref.invalidate(transactionsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existing = widget.existing;
    final api = ref.read(cardsApiProvider);
    return FormSheet(
      title: existing == null ? l10n.cardNew : l10n.cardEdit,
      onSave: () async {
        final body = PaymentCard.body(
          name: _name.text,
          color: _color,
          last4: _last4.text,
        );
        existing == null
            ? await api.create(body)
            : await api.update(existing.id, body);
        _refresh();
      },
      deleteConfirm: existing == null
          ? null
          : l10n.cardDeleteConfirm(existing.name),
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
          decoration: InputDecoration(labelText: l10n.cardName),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.validationRequired : null,
        ),
        const SizedBox(height: Space.md),
        TextFormField(
          controller: _last4,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          decoration: InputDecoration(labelText: l10n.cardLast4),
          validator: (v) => RegExp(r'^\d{4}$').hasMatch(v ?? '')
              ? null
              : l10n.cardLast4Invalid,
        ),
        FieldLabel(l10n.categoryColor),
        ColorPickerRow(
          selected: _color,
          onChanged: (c) => setState(() => _color = c),
        ),
      ],
    );
  }
}
