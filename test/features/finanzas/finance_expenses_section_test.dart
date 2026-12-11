import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:rancho/core/theme/app_theme.dart';
import 'package:rancho/features/finanzas/domain/repositories/finances_repository.dart';
import 'package:rancho/features/finanzas/domain/entities/finance_expense.dart';
import 'package:rancho/features/finanzas/presentation/providers/finances_providers.dart';
import 'package:rancho/features/finanzas/presentation/screens/finance_expenses_screen_section.dart';
import 'package:rancho/features/finanzas/presentation/widgets/finance_expenses_section.dart';
import 'package:rancho/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rancho/features/animales/group_meat_providers.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/model/catalogoItem/catalogo_item.dart';
import 'fixtures/group_economics_fixtures.dart';

void main() {
  testWidgets(
    'usual native expense card edits and deletes without changing its source target',
    (tester) async {
      final repository = _ExpenseFlowRepository()..native = true;
      await _pumpExpensesScreen(tester, repository);
      final card = find.byKey(
        ValueKey(AppWidgetKeys.financeExpenseCard(_expense.id)),
      );
      await tester.tap(card);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey(AppWidgetKeys.financeExpenseAmount)),
        '53.25',
      );
      final save = find.byKey(
        const ValueKey(AppWidgetKeys.financeExpenseSubmit),
      );
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        repository.updatedDrafts.single.targetKind,
        FinanceExpenseTargetKind.groupPeriod,
      );
      expect(repository.updatedDrafts.single.targetId, 'period-1');
      expect(repository.updatedDrafts.single.operationId, isNotNull);
      expect(repository.updatedDrafts.single.amount, 53.25);
      await tester.longPress(card);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey(AppWidgetKeys.financeExpenseDeleteConfirm)),
      );
      await tester.pumpAndSettle();
      expect(
        repository.deletedExpenses.single.targetKind,
        FinanceExpenseTargetKind.groupPeriod,
      );
      expect(repository.deletedExpenses.single.farmId, 'farm-1');
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'native form freezes uncertain submission and keeps farm and operation on retry',
    (tester) async {
      final repository = _ExpenseFlowRepository()
        ..native = true
        ..failNext = true;
      await _pumpExpensesScreen(tester, repository);
      await tester.tap(
        find.byKey(const ValueKey(AppWidgetKeys.financeExpensesAdd)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey(AppWidgetKeys.financeExpenseAmount)),
        '18.75',
      );
      await tester.enterText(
        find.byKey(const ValueKey(AppWidgetKeys.financeExpenseCategory)),
        'Health',
      );
      final submit = find.byKey(
        const ValueKey(AppWidgetKeys.financeExpenseSubmit),
      );
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repository.createdDrafts, hasLength(1));
      expect(repository.createdDrafts.single.farmId, 'farm-1');
      expect(repository.createdDrafts.single.operationId, isNotNull);
      expect(
        find.byKey(const ValueKey(AppWidgetKeys.financeExpenseForm)),
        findsOneWidget,
      );
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repository.createdDrafts, hasLength(2));
      expect(
        identical(repository.createdDrafts[0], repository.createdDrafts[1]),
        isTrue,
      );
      expect(
        repository.createdDrafts.last.targetKind,
        FinanceExpenseTargetKind.groupPeriod,
      );
      expect(
        find.byKey(const ValueKey(AppWidgetKeys.financeExpenseForm)),
        findsNothing,
      );
    },
  );

  testWidgets('native conflict refreshes actual state before another edit', (
    tester,
  ) async {
    final repository = _ExpenseFlowRepository()
      ..native = true
      ..conflict = true;
    await _pumpExpensesScreen(tester, repository);
    await tester.tap(
      find.byKey(ValueKey(AppWidgetKeys.financeExpenseCard(_expense.id))),
    );
    await tester.pumpAndSettle();
    final submit = find.byKey(
      const ValueKey(AppWidgetKeys.financeExpenseSubmit),
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(repository.updatedDrafts, hasLength(1));
    expect(repository.expenseReads, 2);
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseForm)),
      findsNothing,
    );
  });
  testWidgets('dashboard remains usable at 320dp and 2x text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 760);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var edits = 0;
    var deletes = 0;

    await tester.pumpWidget(
      _app(
        ExpensesDashboard(
          snapshot: _snapshot,
          today: DateTime(2026, 9, 25),
          busy: false,
          onRefresh: () async {},
          onAdd: () {},
          onEdit: (_) => edits++,
          onDelete: (_) => deletes++,
        ),
        textScaler: const TextScaler.linear(2),
      ),
    );

    expect(find.text(r'$42.50'), findsNWidgets(3));
    expect(find.text('1'), findsOneWidget);
    final card = find.byKey(
      ValueKey(AppWidgetKeys.financeExpenseCard('expense-1')),
    );
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.longPress(card);

    expect(edits, 1);
    expect(deletes, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit form keeps the target immutable and validates amount', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        FinanceExpenseForm(
          targets: _targets,
          today: DateTime(2026, 9, 25),
          expense: _expense,
        ),
      ),
    );

    final dropdown = tester
        .widget<DropdownButtonFormField<FinanceExpenseTarget>>(
          find.byKey(const ValueKey(AppWidgetKeys.financeExpenseTarget)),
        );
    expect(dropdown.onChanged, isNull);

    await tester.enterText(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseAmount)),
      '0',
    );
    await tester.tap(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseSubmit)),
    );
    await tester.pump();

    expect(find.text('Ingresa un monto mayor que cero.'), findsOneWidget);
  });

  testWidgets('opens the add form and submits through the screen boundary', (
    tester,
  ) async {
    final repository = _ExpenseFlowRepository();
    await _pumpExpensesScreen(tester, repository);

    await tester.tap(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpensesAdd)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseForm)),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseAmount)),
      '18.75',
    );
    await tester.enterText(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseCategory)),
      'Alimento',
    );
    await tester.enterText(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseNote)),
      'Compra urgente',
    );
    final submit = find.byKey(
      const ValueKey(AppWidgetKeys.financeExpenseSubmit),
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(repository.createdDrafts, hasLength(1));
    final draft = repository.createdDrafts.single;
    expect(draft.targetKind, FinanceExpenseTargetKind.cycle);
    expect(draft.targetId, 'cycle-1');
    expect(draft.amount, 18.75);
    expect(draft.category, 'Alimento');
    expect(draft.note, 'Compra urgente');
    expect(repository.expenseReads, 2);
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseForm)),
      findsNothing,
    );
  });

  testWidgets('long-press delete supports cancel and confirm', (tester) async {
    final repository = _ExpenseFlowRepository();
    await _pumpExpensesScreen(tester, repository);
    final card = find.byKey(
      ValueKey(AppWidgetKeys.financeExpenseCard(_expense.id)),
    );
    await tester.ensureVisible(card);

    await tester.longPress(card);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseDeleteDialog)),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseDeleteCancel)),
    );
    await tester.pumpAndSettle();
    expect(repository.deletedExpenses, isEmpty);

    await tester.longPress(card);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseDeleteConfirm)),
    );
    await tester.pumpAndSettle();

    expect(repository.deletedExpenses, [same(_expense)]);
    expect(repository.expenseReads, 2);
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeExpenseDeleteDialog)),
      findsNothing,
    );
  });
}

Widget _app(Widget child, {TextScaler textScaler = TextScaler.noScaling}) =>
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: widget!,
      ),
      home: Scaffold(body: child),
    );

Future<void> _pumpExpensesScreen(
  WidgetTester tester,
  FinancesRepository repository,
) async {
  final container = ProviderContainer.test(
    overrides: [
      financesRepositoryProvider.overrideWithValue(repository),
      groupMeatRepositoryProvider.overrideWithValue(_NativeTargetRepository()),
      propositosProvider('farm-1').overrideWith(
        (ref) async => const [
          CatalogoItem(
            id: 'purpose-1',
            nombre: 'Carne A',
            calculationCode: 'carne',
          ),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _app(const FinanceExpensesScreenSection(farmId: 'farm-1')),
    ),
  );
  await tester.pump();
  await tester.pump();
}

final class _ExpenseFlowRepository extends Fake implements FinancesRepository {
  bool native = false;
  bool failNext = false;
  bool conflict = false;
  var expenseReads = 0;
  final updatedDrafts = <FinanceExpenseDraft>[];
  final createdDrafts = <FinanceExpenseDraft>[];
  final deletedExpenses = <FinanceExpense>[];

  @override
  Future<FinanceExpensesSnapshot> getExpenses(String farmId) async {
    expenseReads++;
    return native ? _nativeSnapshot : _snapshot;
  }

  @override
  Future<void> createExpense(String farmId, FinanceExpenseDraft draft) async {
    createdDrafts.add(draft);
    if (failNext) {
      failNext = false;
      throw const PostgrestException(
        message: 'Uncertain response',
        code: '503',
      );
    }
  }

  @override
  Future<void> updateExpense(
    String farmId,
    FinanceExpense expense,
    FinanceExpenseDraft draft,
  ) async {
    updatedDrafts.add(draft);
    if (conflict) {
      throw const PostgrestException(message: 'Stale', code: '40001');
    }
  }

  @override
  Future<void> deleteExpense(String farmId, FinanceExpense expense) async {
    deletedExpenses.add(expense);
  }
}

final _targets = [
  FinanceExpenseTarget(
    kind: FinanceExpenseTargetKind.cycle,
    id: 'cycle-1',
    label: 'Engorde norte',
    startsOn: DateTime(2026, 9),
    endsOnExclusive: DateTime(2026, 10),
  ),
  FinanceExpenseTarget(
    kind: FinanceExpenseTargetKind.legacyMixture,
    id: 'mixture-1',
    label: 'Gallinero',
    startsOn: DateTime(2026, 9),
    endsOnExclusive: null,
  ),
];

final _expense = FinanceExpense(
  id: 'expense-1',
  targetKind: FinanceExpenseTargetKind.cycle,
  targetId: 'cycle-1',
  targetLabel: 'Engorde norte',
  occurredOn: DateTime(2026, 9, 20),
  amount: 42.5,
  category: 'Veterinaria',
  note: 'Control sanitario',
  createdAt: DateTime(2026, 9, 20, 10),
  updatedAt: DateTime(2026, 9, 20, 10),
  canMutate: true,
);

final _snapshot = FinanceExpensesSnapshot(
  farmId: 'farm-1',
  role: 'editor',
  canEdit: true,
  targets: _targets,
  expenses: [_expense],
);

final _nativeSnapshot = FinanceExpensesSnapshot(
  farmId: 'farm-1',
  role: 'editor',
  canEdit: true,
  targets: [
    FinanceExpenseTarget(
      kind: FinanceExpenseTargetKind.groupPeriod,
      id: 'period-1',
      label: 'North · Meat A',
      startsOn: DateTime(2026, 9),
      endsOnExclusive: null,
      farmId: 'farm-1',
    ),
  ],
  expenses: [
    FinanceExpense(
      id: _expense.id,
      targetKind: FinanceExpenseTargetKind.groupPeriod,
      targetId: 'period-1',
      targetLabel: 'North · Meat A',
      occurredOn: _expense.occurredOn,
      amount: _expense.amount,
      category: _expense.category,
      note: null,
      createdAt: _expense.createdAt,
      updatedAt: _expense.updatedAt,
      canMutate: true,
      farmId: 'farm-1',
      operationId: 'delete-operation',
    ),
  ],
);

class _NativeTargetRepository extends Fake implements GroupMeatRepository {
  @override
  Future<List<GroupEconomicsPeriod>> periods(String farmId) async => [
    GroupEconomicsPeriod(
      periodId: 'period-1',
      farmId: farmId,
      groupId: 'group-1',
      groupName: 'North',
      purposeId: 'purpose-1',
      startsOn: DateTime(2026, 9),
      closedOn: null,
      source: GroupMetricsSource.live,
      metricsVersion: 'group-economics.forward.v3',
      snapshotId: null,
      metrics: groupPage().items.single.metrics,
    ),
  ];
}
