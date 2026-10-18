import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals_app/app/theme.dart';
import 'package:goals_app/core/network/crud.dart';
import 'package:goals_app/core/storage/prefs.dart';
import 'package:goals_app/core/ui/widgets.dart';
import 'package:goals_app/core/utils/money.dart';
import 'package:goals_app/features/accounts/data/account.dart';
import 'package:goals_app/features/cards/data/payment_card.dart';
import 'package:goals_app/features/categories/data/category.dart';
import 'package:goals_app/features/dashboard/data/summary.dart';
import 'package:goals_app/features/transactions/data/transaction.dart';
import 'package:goals_app/features/transactions/presentation/transaction_form.dart';
import 'package:goals_app/l10n/app_localizations.dart';

import 'helpers.dart';

class FakeTransactionsApi extends CrudApi<Transaction> {
  FakeTransactionsApi() : super(Dio(), '/transactions', Transaction.fromJson);

  final created = <Map<String, dynamic>>[];

  @override
  Future<Transaction> create(Map<String, dynamic> body) async {
    created.add(body);
    return Transaction.fromJson({...body, 'id': created.length});
  }
}

void main() {
  group('parseo de modelos', () {
    test('Transaction con DECIMAL como string y relaciones anidadas', () {
      final t = Transaction.fromJson({
        'id': 7,
        'type': 'expense',
        'description': 'Super',
        'amount': '54.20',
        'date': '2026-10-17',
        'paymentMethod': 'card',
        'Category': {
          'id': 2,
          'name': 'Food',
          'color': '#f59e0b',
          'type': 'expense',
          'monthlyBudget': null,
        },
        'Card': {'id': 3, 'name': 'Visa', 'color': '#0ea5e9', 'last4': '4242'},
        'Account': null,
      });
      expect(t.amount, 54.20);
      expect(t.date, DateTime(2026, 10, 17));
      expect(t.category!.name, 'Food');
      expect(t.category!.color, const Color(0xFFF59E0B));
      expect(t.card!.label, 'Visa ••4242');
      expect(t.account, isNull);
      expect(t.paymentMethod, PaymentMethod.card);
    });

    test('Summary ordena categorías de mayor a menor', () {
      final s = Summary.fromJson({
        'totals': {'income': 3200, 'expense': 120.5, 'balance': 3079.5},
        'categories': [
          {'name': 'A', 'amount': 20, 'color': '#000000'},
          {'name': 'B', 'amount': 100.5, 'color': '#ffffff'},
        ],
        'budgetAmount': '400.00',
      });
      expect(s.categories.map((c) => c.name), ['B', 'A']);
      expect(s.budgetAmount, 400);
      expect(s.balance, 3079.5);
    });
  });

  group('transactionBody', () {
    final date = DateTime(2026, 10, 18);

    test('un ingreso nunca lleva tarjeta', () {
      final body = transactionBody(
        type: TxType.income,
        description: 'Sueldo',
        amount: 100,
        date: date,
        method: PaymentMethod.card,
        cardId: 3,
      );
      expect(body['paymentMethod'], 'cash');
      expect(body['cardId'], isNull);
      expect(body['date'], '2026-10-18');
    });

    test('solo envía el id del método elegido', () {
      final body = transactionBody(
        type: TxType.expense,
        description: 'x',
        amount: 1,
        date: date,
        method: PaymentMethod.account,
        cardId: 3,
        accountId: 9,
      );
      expect(body['cardId'], isNull);
      expect(body['accountId'], 9);
    });
  });

  group('parseAmount', () {
    test('acepta coma o punto decimal y separadores de miles', () {
      expect(parseAmount('12,5'), 12.5);
      expect(parseAmount('12.5'), 12.5);
      expect(parseAmount('1.234,50'), 1234.5);
      expect(parseAmount('1,234.50'), 1234.5);
      expect(parseAmount(r'$ 40'), 40);
      expect(parseAmount(''), isNull);
      expect(parseAmount('abc'), isNull);
    });
  });

  testWidgets('registro rápido: teclado → monto → guardar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final api = FakeTransactionsApi();
    final prefs = await memoryPrefs();
    const food = Category(
      id: 2,
      name: 'Food',
      color: Color(0xFFF59E0B),
      type: TxType.expense,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          transactionsApiProvider.overrideWithValue(api),
          transactionsProvider.overrideWith((_) async => const []),
          categoriesProvider.overrideWith((_) async => const [food]),
          cardsProvider.overrideWith((_) async => const <PaymentCard>[]),
          accountsProvider.overrideWith((_) async => const <Account>[]),
          summaryProvider.overrideWith(
            (_, _) async => throw UnimplementedError(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showTransactionSheet(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Sin monto no guarda.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount greater than 0'), findsOneWidget);
    expect(api.created, isEmpty);

    for (final key in ['1', '2', '.', '5']) {
      await tester.tap(find.text(key).last);
      await tester.pump();
    }
    expect(find.text(r'$12.5'), findsOneWidget);

    await tester.tap(find.text('Food'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(api.created, hasLength(1));
    final body = api.created.single;
    expect(body['amount'], 12.5);
    expect(body['type'], 'expense');
    expect(body['categoryId'], 2);
    expect(body['paymentMethod'], 'cash');
    // Descripción vacía → nombre de la categoría (el servidor la exige).
    expect(body['description'], 'Food');
    expect(find.text('Transaction saved'), findsOneWidget);
  });

  testWidgets('diálogo de monto: guarda y cierra sin errores', (tester) async {
    double? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await showAmountDialog(context, title: 'Budget'),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '1.234,5');
    await tester.tap(find.text('Save'));
    // Antes fallaba aquí: el controller se liberaba durante la animación.
    await tester.pumpAndSettle();
    expect(result, 1234.5);
    expect(find.text('Budget'), findsNothing);
  });
}
