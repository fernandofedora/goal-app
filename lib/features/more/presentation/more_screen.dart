import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/currencies.dart';
import '../../auth/presentation/session_controller.dart';

final _packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

/// Pestaña "Más": secciones secundarias, preferencias y cierre de sesión.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final settings = ref.watch(settingsProvider);
    final version = ref.watch(_packageInfoProvider).value?.version;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        children: [
          if (user != null)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  user.firstName.isEmpty
                      ? '?'
                      : user.firstName[0].toUpperCase(),
                ),
              ),
              title: Text(user.name),
              subtitle: Text(user.email),
            ),
          SectionHeader(l10n.moreFinanceSection),
          _NavTile(
            Icons.savings_outlined,
            l10n.moreSavings,
            () => context.push('/more/savings'),
          ),
          _NavTile(
            Icons.event_repeat_outlined,
            l10n.moreScheduled,
            () => context.push('/more/scheduled'),
          ),
          _NavTile(
            Icons.show_chart,
            l10n.moreCharts,
            () => context.push('/more/charts'),
          ),
          _NavTile(
            Icons.category_outlined,
            l10n.moreCategories,
            () => context.push('/more/categories'),
          ),
          _NavTile(
            Icons.account_balance_outlined,
            l10n.moreAccounts,
            () => context.push('/more/accounts'),
          ),
          _NavTile(
            Icons.credit_card_outlined,
            l10n.moreCards,
            () => context.push('/more/cards'),
          ),
          SectionHeader(l10n.morePreferencesSection),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l10n.moreLanguage),
            subtitle: Text(_languageName(context, settings.locale)),
            onTap: () => _pickLanguage(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.contrast),
            title: Text(l10n.moreTheme),
            subtitle: Text(_themeName(context, settings.themeMode)),
            onTap: () => _pickTheme(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(l10n.moreCurrency),
            subtitle: Text(
              '${settings.currencyCode} · ${currencyFor(settings.currencyCode).name}',
            ),
            onTap: () => _pickCurrency(context, ref),
          ),
          SectionHeader(l10n.moreAccountSection),
          _NavTile(
            Icons.person_outline,
            l10n.moreProfile,
            () => context.push('/more/profile'),
          ),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              l10n.moreLogout,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _confirmLogout(context, ref),
          ),
          if (version != null)
            Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Text(
                l10n.moreVersion(version),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _languageName(BuildContext context, Locale? locale) {
    final code =
        locale?.languageCode ?? Localizations.localeOf(context).languageCode;
    return code == 'es'
        ? context.l10n.languageSpanish
        : context.l10n.languageEnglish;
  }

  static String _themeName(BuildContext context, ThemeMode mode) =>
      switch (mode) {
        ThemeMode.system => context.l10n.themeSystem,
        ThemeMode.light => context.l10n.themeLight,
        ThemeMode.dark => context.l10n.themeDark,
      };

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final current = Localizations.localeOf(context).languageCode;
    final code = await _pickOne<String>(
      context,
      title: context.l10n.moreLanguage,
      selected: current,
      options: {
        'en': context.l10n.languageEnglish,
        'es': context.l10n.languageSpanish,
      },
    );
    if (code != null) {
      await ref.read(settingsProvider.notifier).setLanguage(code);
    }
  }

  Future<void> _pickTheme(BuildContext context, WidgetRef ref) async {
    final mode = await _pickOne<ThemeMode>(
      context,
      title: context.l10n.moreTheme,
      selected: ref.read(settingsProvider).themeMode,
      options: {for (final m in ThemeMode.values) m: _themeName(context, m)},
    );
    if (mode != null) {
      await ref.read(settingsProvider.notifier).setThemeMode(mode);
    }
  }

  Future<void> _pickCurrency(BuildContext context, WidgetRef ref) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _CurrencyPicker(selected: ref.read(settingsProvider).currencyCode),
    );
    if (code != null) {
      await ref.read(settingsProvider.notifier).setCurrency(code);
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.moreLogoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.moreLogout),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(sessionControllerProvider.notifier).logout();
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile(this.icon, this.title, this.onTap);

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

/// Diálogo de selección simple con radio buttons.
Future<T?> _pickOne<T>(
  BuildContext context, {
  required String title,
  required T selected,
  required Map<T, String> options,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        RadioGroup<T>(
          groupValue: selected,
          onChanged: (v) => Navigator.pop(context, v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in options.entries)
                RadioListTile<T>(value: entry.key, title: Text(entry.value)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Lista de monedas con búsqueda; las populares van primero.
class _CurrencyPicker extends StatefulWidget {
  const _CurrencyPicker({required this.selected});

  final String selected;

  @override
  State<_CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<_CurrencyPicker> {
  String _query = '';

  List<Currency> get _items {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      final popular = popularCurrencyCodes.map(currencyFor).toList();
      return [
        ...popular,
        ...allCurrencies.where((c) => !popularCurrencyCodes.contains(c.code)),
      ];
    }
    return allCurrencies
        .where(
          (c) =>
              c.code.toLowerCase().contains(q) ||
              c.name.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.gutter,
              0,
              Space.gutter,
              Space.sm,
            ),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: context.l10n.commonSearch,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final c = items[i];
                final selected = c.code == widget.selected;
                return ListTile(
                  leading: SizedBox(
                    width: 48,
                    child: Text(
                      c.symbol,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  title: Text(c.code),
                  subtitle: Text(c.name),
                  trailing: selected ? const Icon(Icons.check) : null,
                  selected: selected,
                  onTap: () => Navigator.pop(context, c.code),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
