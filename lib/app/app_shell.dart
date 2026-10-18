import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/network/cached.dart';
import '../core/ui/l10n.dart';
import '../features/transactions/presentation/transaction_form.dart';
import 'theme.dart';

/// Barra inferior: Inicio · Movimientos · [+] · Presupuestos · Más.
///
/// El "+" no es una pestaña: abre el registro rápido encima de la pantalla
/// actual. Por eso los índices de la barra (5) no coinciden con las ramas
/// del router (4).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _addIndex = 2;

  int get _barIndex => shell.currentIndex >= _addIndex
      ? shell.currentIndex + 1
      : shell.currentIndex;

  void _onSelected(BuildContext context, int index) {
    if (index == _addIndex) {
      showTransactionSheet(context);
      return;
    }
    final branch = index > _addIndex ? index - 1 : index;
    // Tocar la pestaña activa vuelve a su pantalla raíz.
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: shell),
          if (offline)
            Material(
              color: scheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.gutter,
                  vertical: Space.sm,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off,
                      size: 18,
                      color: scheme.onTertiaryContainer,
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        l10n.offlineBanner,
                        style: TextStyle(color: scheme.onTertiaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _barIndex,
        onDestinationSelected: (i) => _onSelected(context, i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.navTransactions,
          ),
          NavigationDestination(
            icon: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.xs,
              ),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(Radii.button),
              ),
              child: Icon(Icons.add, color: scheme.onPrimary),
            ),
            label: l10n.navAdd,
          ),
          NavigationDestination(
            icon: const Icon(Icons.donut_large_outlined),
            selectedIcon: const Icon(Icons.donut_large),
            label: l10n.navBudgets,
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz),
            label: l10n.navMore,
          ),
        ],
      ),
    );
  }
}
