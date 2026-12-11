import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/core/theme/app_theme.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/ciclos/domain/cycle_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_repository.dart';
import 'package:rancho/features/ciclos/presentation/providers/cycle_providers.dart';
import 'package:rancho/features/finanzas/domain/entities/break_even_point.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/finanzas/domain/repositories/finances_repository.dart';
import 'package:rancho/features/finanzas/presentation/providers/finances_providers.dart';
import 'package:rancho/features/finanzas/presentation/providers/group_economics_providers.dart';
import 'package:rancho/features/finanzas/presentation/screens/finances_screen.dart';
import 'package:rancho/features/finanzas/presentation/widgets/meat_break_even_card.dart';
import 'package:rancho/features/model/grupo/grupo.dart';
import 'package:rancho/l10n/app_localizations.dart';

import 'fixtures/group_economics_fixtures.dart';

const _inventory = [
  Grupo(
    id: groupId,
    granjaId: groupFarmId,
    tipoAnimalId: 'type-1',
    nombre: 'rebaño 2',
  ),
  Grupo(
    id: closedPeriodId,
    granjaId: groupFarmId,
    tipoAnimalId: 'type-2',
    nombre: 'rebaño 2',
  ),
];
const _absent = 'No hay periodos de Carne registrados.';
const _inactive = 'No hay periodo de Carne activo.';

void main() {
  testWidgets('legacy ledger failure cannot hide physical inventory', (
    tester,
  ) async {
    final repository = await _mount(tester, ledgerError: true);
    repository.pending.single.complete(
      GroupEconomicsPage(items: [], readPosition: 0, nextCursor: null),
    );
    await _flush(tester);
    expect(find.text('rebaño 2'), findsNWidgets(2));
    expect(find.text(_absent), findsNWidgets(2));
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeError)),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeEmpty)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'same-name physical groups match periods by ID and only declare absence after last page',
    (tester) async {
      final repository = await _mount(tester);
      expect(find.text('rebaño 2'), findsNWidgets(2));
      expect(find.text(_absent), findsNothing);
      expect(find.text(_inactive), findsNothing);
      repository.pending.single.complete(groupPage(hasMore: true));
      await _flush(tester);
      final first = find.byKey(const ValueKey(groupId));
      final second = find.byKey(const ValueKey(closedPeriodId));
      expect(
        find.descendant(of: first, matching: find.byType(MeatBreakEvenCard)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: second, matching: find.byType(MeatBreakEvenCard)),
        findsNothing,
      );
      expect(find.text(_absent), findsNothing);
      expect(find.text(_inactive), findsNothing);
      await tester.ensureVisible(find.text('Cargar más periodos'));
      await tester.tap(find.text('Cargar más periodos'));
      await tester.pump();
      repository.pending.last.complete(groupPage(closed: true));
      await _flush(tester);
      expect(
        find.descendant(of: first, matching: find.byType(MeatBreakEvenCard)),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: second, matching: find.text(_absent)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: first, matching: find.text(_inactive)),
        findsNothing,
      );
      expect(repository.requests, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'economic read error keeps physical groups and retry does not fabricate zero money',
    (tester) async {
      final repository = await _mount(tester);
      repository.pending.single.completeError(
        StateError('PRIVATE backend details'),
      );
      await _flush(tester);
      expect(find.text('rebaño 2'), findsNWidgets(2));
      expect(find.textContaining('PRIVATE'), findsNothing);
      expect(find.text(_absent), findsNothing);
      expect(find.text(r'$0.00'), findsNothing);
      await tester.ensureVisible(find.text('Reintentar consulta'));
      await tester.tap(find.text('Reintentar consulta'));
      await tester.pump();
      repository.pending.last.complete(
        GroupEconomicsPage(items: [], readPosition: 0, nextCursor: null),
      );
      await _flush(tester);
      expect(find.text(_absent), findsNWidgets(2));
      expect(find.byType(MeatBreakEvenCard), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'closed-only partial read cannot claim no active period; append error retains coverage uncertainty',
    (tester) async {
      final repository = await _mount(tester);
      repository.pending.single.complete(
        groupPage(closed: true, hasMore: true),
      );
      await _flush(tester);
      expect(find.text(_inactive), findsNothing);
      expect(find.text(_absent), findsNothing);
      await tester.ensureVisible(find.text('Cargar más periodos'));
      await tester.tap(find.text('Cargar más periodos'));
      await tester.pump();
      repository.pending.last.completeError(StateError('offline'));
      await _flush(tester);
      expect(find.byType(MeatBreakEvenCard), findsOneWidget);
      expect(find.text(_inactive), findsNothing);
      expect(find.text(_absent), findsNothing);
      await tester.ensureVisible(find.text('Reintentar consulta'));
      await tester.tap(find.text('Reintentar consulta'));
      await tester.pump();
      repository.pending.last.complete(
        GroupEconomicsPage(items: [], readPosition: 3, nextCursor: null),
      );
      await _flush(tester);
      expect(find.text(_inactive), findsOneWidget);
      expect(find.text(_absent), findsOneWidget);
      expect(repository.requests[1].cursor, repository.requests[2].cursor);
    },
  );

  testWidgets(
    'periods missing from current inventory remain inspectable separately',
    (tester) async {
      final repository = await _mount(tester, inventory: const []);
      repository.pending.single.complete(groupPage());
      await _flush(tester);
      expect(
        find.text(
          'Periodos de Carne sin grupo coincidente en el inventario consultado',
        ),
        findsOneWidget,
      );
      expect(find.byType(MeatBreakEvenCard), findsOneWidget);
      expect(find.text('Engorda · Current meat group'), findsOneWidget);
      expect(find.text(_absent), findsNothing);
      expect(
        find.byKey(const ValueKey(AppWidgetKeys.financeEmpty)),
        findsNothing,
      );
    },
  );

  testWidgets(
    'physical cards and period details fit narrow large-text Balance',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repository = await _mount(tester, textScale: 2);
      repository.pending.single.complete(groupPage());
      await _flush(tester);
      await tester.ensureVisible(find.text('Engorda · rebaño 2'));
      expect(find.byType(MeatBreakEvenRing), findsOneWidget);
      expect(find.textContaining(groupId), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<PendingGroupRepository> _mount(
  WidgetTester tester, {
  List<Grupo> inventory = _inventory,
  double textScale = 1,
  bool ledgerError = false,
}) async {
  final repository = PendingGroupRepository();
  final container = ProviderContainer.test(
    overrides: [
      gruposProvider(groupFarmId).overrideWith((ref) async => inventory),
      groupEconomicsRepositoryProvider.overrideWithValue(repository),
      financesRepositoryProvider.overrideWithValue(_Finances(ledgerError)),
      economicsV2RepositoryProvider.overrideWithValue(_Economics()),
      cycleAccessProvider(
        groupFarmId,
      ).overrideWithValue(const AsyncData(CycleAccess(CycleRole.viewer))),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox.shrink(),
        ),
        home: const FinancesScreen(farmId: groupFarmId),
      ),
    ),
  );
  await _flush(tester);
  return repository;
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

class _Finances extends Fake implements FinancesRepository {
  _Finances(this.fail);
  final bool fail;
  @override
  Future<List<BreakEvenPoint>> getBreakEvenPoints(String farmId) async {
    if (fail) throw StateError('Unavailable legacy ledger');
    return const [];
  }
}

class _Economics extends Fake implements EconomicsV2Repository {
  @override
  Future<EconomicsV2FarmAccess> getAccess(String farmId) async =>
      EconomicsV2FarmAccess(
        farmId: farmId,
        enabled: true,
        role: 'viewer',
        canEdit: false,
      );
}
