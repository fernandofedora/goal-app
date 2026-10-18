import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../budgets/data/budget.dart';
import '../../dashboard/data/summary.dart';
import 'transaction.dart';

extension FinanceRefresh on WidgetRef {
  /// Tras crear, editar o borrar algo que afecta los totales.
  void refreshFinanceData() {
    invalidate(transactionsProvider);
    invalidate(summaryProvider);
    invalidate(budgetsProvider);
  }
}
