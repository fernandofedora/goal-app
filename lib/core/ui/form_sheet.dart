import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import 'common.dart';
import 'l10n.dart';
import 'widgets.dart';

/// Hoja inferior con formulario: título, campos, Guardar y (opcional)
/// Eliminar. Se usa en categorías, cuentas y tarjetas.
class FormSheet extends StatefulWidget {
  const FormSheet({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.onDelete,
    this.deleteConfirm,
  });

  final String title;
  final List<Widget> children;

  /// Lanza si falla; el error se muestra en un snackbar.
  final Future<void> Function() onSave;
  final Future<void> Function()? onDelete;

  /// Mensaje del diálogo de confirmación antes de [onDelete].
  final String? deleteConfirm;

  @override
  State<FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<FormSheet> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      // Dentro de la hoja: un snackbar quedaría tapado por ella.
      if (mounted) setState(() => _error = describeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final message = widget.deleteConfirm;
    if (message != null && !await confirmDelete(context, message)) return;
    await _run(widget.onDelete!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Space.gutter,
          0,
          Space.gutter,
          Space.xl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (widget.onDelete != null)
                    IconButton(
                      tooltip: context.l10n.commonDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        color: theme.colorScheme.error,
                      ),
                      onPressed: _saving ? null : _delete,
                    ),
                ],
              ),
              const SizedBox(height: Space.lg),
              ...widget.children,
              const SizedBox(height: Space.xl),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              PrimaryButton(
                label: context.l10n.commonSave,
                loading: _saving,
                onPressed: () {
                  if (_formKey.currentState!.validate()) _run(widget.onSave);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool?> showFormSheet(BuildContext context, Widget sheet) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => sheet,
    );

/// Etiqueta pequeña sobre un grupo de campos.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg, bottom: Space.sm),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}

/// Campo de fecha que abre el selector del sistema.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.input),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: firstDate ?? DateTime(2000),
          lastDate: lastDate ?? DateTime(2100),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.event_outlined),
        ),
        child: Text(DateFormat.yMMMd(locale).format(value)),
      ),
    );
  }
}
