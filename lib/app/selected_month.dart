import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mes que muestran Inicio, Movimientos y Presupuestos (compartido entre las
/// pestañas). Siempre el día 1 del mes.
class SelectedMonthController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previous() => state = DateTime(state.year, state.month - 1);

  void next() {
    if (!canGoNext) return;
    state = DateTime(state.year, state.month + 1);
  }

  void set(DateTime month) => state = DateTime(month.year, month.month);

  /// No se navega a meses futuros.
  bool get canGoNext {
    final now = DateTime.now();
    return state.isBefore(DateTime(now.year, now.month));
  }
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonthController, DateTime>(
      SelectedMonthController.new,
    );

/// Valor de `period` para `GET /stats/summary` (`YYYY-MM`).
String periodKey(DateTime month) =>
    '${month.year}-${month.month.toString().padLeft(2, '0')}';

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;
