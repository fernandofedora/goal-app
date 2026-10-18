import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/selected_month.dart';
import '../../app/theme.dart';
import 'l10n.dart';
import 'widgets.dart';

/// `‹ octubre 2026 ›` para cambiar el mes compartido.
class MonthSwitcher extends ConsumerWidget {
  const MonthSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final controller = ref.read(selectedMonthProvider.notifier);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = DateFormat.yMMMM(locale).format(month);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_left),
          onPressed: controller.previous,
        ),
        Text(
          label[0].toUpperCase() + label.substring(1),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_right),
          onPressed: controller.canGoNext ? controller.next : null,
        ),
      ],
    );
  }
}

/// Muestra loading (skeletons), error (con reintento) o datos.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.builder,
    required this.onRetry,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    // Con datos previos se siguen mostrando mientras se recarga.
    if (value.hasValue) return builder(value.requireValue);
    if (value.hasError) {
      return ErrorState(error: value.error!, onRetry: onRetry);
    }
    return loading ?? const ListSkeleton();
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: describeError(context, error),
      action: OutlinedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: Text(context.l10n.commonRetry),
      ),
    );
  }
}

class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Space.gutter),
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: Space.lg),
      itemBuilder: (_, _) => const Row(
        children: [
          Skeleton(width: 40, height: 40, radius: 20),
          SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 140),
                SizedBox(height: Space.sm),
                Skeleton(width: 90, height: 12),
              ],
            ),
          ),
          Skeleton(width: 64),
        ],
      ),
    );
  }
}

/// Confirmación para acciones destructivas. Devuelve `true` si se acepta.
Future<bool> confirmDelete(BuildContext context, String message) async {
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.commonDeleteTitle),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
            minimumSize: const Size(64, 40),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.commonDelete),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Punto de color (categorías, cuentas, tarjetas).
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {super.key, this.size = 12});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Ícono circular con el color de la categoría.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({super.key, required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 20,
    backgroundColor: color.withValues(alpha: 0.15),
    child: Icon(icon, color: color, size: 20),
  );
}

/// Barra de progreso de presupuesto: ámbar desde 80 %, roja al excederse.
class BudgetBar extends StatelessWidget {
  const BudgetBar({super.key, required this.spent, required this.limit});

  final double spent;
  final double limit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final ratio = limit <= 0 ? 0.0 : spent / limit;
    final color = ratio > 1
        ? colors.expense
        : ratio >= 0.8
        ? colors.warning
        : scheme.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: ratio.clamp(0, 1).toDouble(),
        minHeight: 10,
        color: color,
        backgroundColor: scheme.surfaceContainerHighest,
      ),
    );
  }
}

/// Paleta para elegir color de categorías, cuentas y tarjetas.
const pickerColors = <Color>[
  Color(0xFF8B5CF6),
  Color(0xFF6366F1),
  Color(0xFF3B82F6),
  Color(0xFF0EA5E9),
  Color(0xFF06B6D4),
  Color(0xFF10B981),
  Color(0xFF84CC16),
  Color(0xFFF59E0B),
  Color(0xFFF97316),
  Color(0xFFEF4444),
  Color(0xFFEC4899),
  Color(0xFF64748B),
];

class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Color selected;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        for (final c in pickerColors)
          InkResponse(
            onTap: () => onChanged(c),
            radius: 22,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: c.toARGB32() == selected.toARGB32()
                    ? Border.all(color: onSurface, width: 3)
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
