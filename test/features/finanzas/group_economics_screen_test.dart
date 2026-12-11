import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/core/theme/app_theme.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/finanzas/presentation/providers/group_economics_providers.dart';
import 'package:rancho/features/finanzas/presentation/screens/group_economics_screen.dart';
import 'package:rancho/features/finanzas/presentation/widgets/group_economics_period_tile.dart';
import 'package:rancho/l10n/app_localizations.dart';

import 'fixtures/group_economics_fixtures.dart';

void main() {
  testWidgets('loading, safe error, retry and empty state use real providers', (
    tester,
  ) async {
    final repository = await _pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.pending.single.completeError(
      StateError('SECRET backend response'),
    );
    await _flush(tester);
    expect(
      find.textContaining('No pudimos consultar los grupos.'),
      findsOneWidget,
    );
    expect(find.textContaining('SECRET'), findsNothing);
    await tester.tap(find.text('Reintentar consulta'));
    await tester.pump();
    expect(repository.requests, hasLength(2));
    repository.pending.last.complete(
      GroupEconomicsPage(items: [], readPosition: 0, nextCursor: null),
    );
    await _flush(tester);
    expect(
      find.text('Aún no hay periodos de grupos de carne.'),
      findsOneWidget,
    );
    expect(find.text('Posición de lectura: 0'), findsOneWidget);
    await tester.tap(find.text('Actualizar periodos'));
    await tester.pump();
    expect(repository.requests.last.cursor, isNull);
    repository.pending.last.complete(groupPage());
    await _flush(tester);
    expect(find.text('Current meat group'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'expands actual metrics and distinguishes live from saved snapshots',
    (tester) async {
      final repository = await _pumpScreen(tester);
      repository.pending.single.complete(
        GroupEconomicsPage(
          items: [...groupPage().items, ...groupPage(closed: true).items],
          readPosition: 3,
          nextCursor: null,
        ),
      );
      await _flush(tester);
      expect(find.text('Datos actuales · periodo abierto'), findsOneWidget);
      expect(
        find.text('Instantánea guardada · periodo cerrado'),
        findsOneWidget,
      );
      expect(find.text('Periodo: 1 sept 2026 → En curso'), findsOneWidget);
      expect(find.text('Periodo: 1 ago 2026 → 31 ago 2026'), findsOneWidget);
      await tester.tap(find.text('Current meat group'));
      await tester.pumpAndSettle();
      final live = find.ancestor(
        of: find.text('Current meat group'),
        matching: find.byType(GroupEconomicsPeriodTile),
      );
      expect(
        find.descendant(of: live, matching: find.text(r'$325.00')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: live, matching: find.text(r'-$325.00')),
        findsOneWidget,
      );
      final undefined = find.descendant(
        of: live,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is GroupEconomicsMetricRow &&
              widget.label == 'Equilibrio (kg)',
        ),
      );
      expect(
        tester.widget<GroupEconomicsMetricRow>(undefined).value,
        'No disponible',
      );
      final zero = find.descendant(
        of: live,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is GroupEconomicsMetricRow &&
              widget.label == 'Ingresos reales por ventas',
        ),
      );
      expect(tester.widget<GroupEconomicsMetricRow>(zero).value, r'$0.00');
      await tester.tap(find.text('Current meat group'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Historic meat group'));
      await tester.tap(find.text('Historic meat group'));
      await tester.pumpAndSettle();
      expect(find.text(r'-$75.00'), findsOneWidget);
      expect(find.text('Instantánea: $groupSnapshotId'), findsOneWidget);
      expect(
        find.text('Contrato de métricas: group-meat-snapshot.forward.v3'),
        findsOneWidget,
      );
      expect(repository.requests, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'append failure preserves list and retry appends another period of same group',
    (tester) async {
      final repository = await _pumpScreen(tester);
      repository.pending.single.complete(groupPage(hasMore: true));
      await _flush(tester);
      await tester.tap(find.text('Cargar más periodos'));
      await tester.pump();
      expect(find.text('Current meat group'), findsOneWidget);
      repository.pending.last.completeError(StateError('offline'));
      await _flush(tester);
      expect(
        find.textContaining('Los resultados anteriores se conservan.'),
        findsOneWidget,
      );
      expect(find.text('Current meat group'), findsOneWidget);
      await tester.tap(find.text('Reintentar consulta'));
      await tester.pump();
      repository.pending.last.complete(groupPage(closed: true));
      await _flush(tester);
      expect(find.text('Current meat group'), findsOneWidget);
      expect(find.text('Historic meat group'), findsOneWidget);
      expect(find.text('Cargar más periodos'), findsNothing);
      expect(repository.requests[1].cursor, repository.requests[2].cursor);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('expanded details fit a narrow screen and large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = await _pumpScreen(tester, textScale: 2);
    repository.pending.single.complete(groupPage());
    await _flush(tester);
    await tester.tap(find.text('Current meat group'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupEconomicsMetricRow), findsNWidgets(17));
    expect(tester.takeException(), isNull);
  });
}

Future<PendingGroupRepository> _pumpScreen(
  WidgetTester tester, {
  double textScale = 1,
}) async {
  final repository = PendingGroupRepository();
  final container = ProviderContainer.test(
    overrides: [groupEconomicsRepositoryProvider.overrideWithValue(repository)],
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
        home: const GroupEconomicsScreen(farmId: groupFarmId),
      ),
    ),
  );
  return repository;
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}
