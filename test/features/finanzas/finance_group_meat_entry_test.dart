import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:rancho/core/theme/app_theme.dart';
import 'package:rancho/features/ciclos/domain/cycle_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_repository.dart';
import 'package:rancho/features/ciclos/presentation/providers/cycle_providers.dart';
import 'package:rancho/features/ciclos/presentation/screens/finance_cycles_section.dart';
import 'package:rancho/features/finanzas/domain/repositories/finances_repository.dart';
import 'package:rancho/features/finanzas/presentation/providers/finances_providers.dart';
import 'package:rancho/features/finanzas/presentation/screens/finances_screen.dart';
import 'package:rancho/l10n/app_localizations.dart';

void main() {
  testWidgets('Finance exposes a separate meat Groups entry without a cycle', (
    tester,
  ) async {
    final finances = MockFinancesRepository();
    final economics = MockEconomicsRepository();
    when(() => finances.getBreakEvenPoints('farm-1'))
        .thenAnswer((_) async => const []);
    when(() => economics.getAccess('farm-1')).thenAnswer(
      (_) async => const EconomicsV2FarmAccess(
        farmId: 'farm-1',
        enabled: true,
        role: 'owner',
        canEdit: true,
      ),
    );
    when(() => economics.getCycleSummaries('farm-1'))
        .thenAnswer((_) async => const []);

    // Match the existing FinancesScreen harness; never initialize Supabase.
    final container = ProviderContainer.test(
      overrides: [
        financesRepositoryProvider.overrideWithValue(finances),
        economicsV2RepositoryProvider.overrideWithValue(economics),
        cycleAccessProvider('farm-1').overrideWithValue(
          const AsyncData(CycleAccess(CycleRole.owner)),
        ),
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
          home: const FinancesScreen(farmId: 'farm-1'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // A build/auth/network error is not the intended behavior RED.
    expect(tester.takeException(), isNull);
    expect(find.byType(FinancesScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeEmpty)),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeBalanceTab)),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey(AppWidgetKeys.financeCyclesTab)),
      findsOneWidget,
    );
    verify(() => finances.getBreakEvenPoints('farm-1')).called(1);

    final l10n = AppLocalizations.of(
      tester.element(find.byType(FinancesScreen)),
    );
    // Groups has no localization getter yet. Keep this observable copy contract
    // here until production localization exists; reuse the current meat label.
    final groupEntry = find.textContaining(
      RegExp(
        '^Grupos\\s*[—·-]\\s*${RegExp.escape(l10n.economicsV2PurposeCarne)}\$',
        caseSensitive: false,
      ),
      findRichText: true,
    );
    expect(
      groupEntry,
      findsOneWidget,
      reason: 'Finance must expose Groups — meat without opening a cycle.',
    );
    expect(groupEntry.hitTestable(), findsOneWidget);
    expect(
      find.ancestor(of: groupEntry, matching: find.byType(FinanceCyclesSection)),
      findsNothing,
      reason: 'The Groups entry must not belong to the legacy cycle workspace.',
    );
  });
}

class MockFinancesRepository extends Mock implements FinancesRepository {}

class MockEconomicsRepository extends Mock implements EconomicsV2Repository {}

// Deferred coverage, NOT implemented by this entry test:
// - Transport: all five list_group_economics named parameters, explicit null
//   initial cursors, complete continuation cursors, and no four-argument RPC.
// - Parsing: open/live and closed/snapshot periods, stable period/group IDs,
//   actual costs/revenue/profit, and unavailable (not zero) nullable metrics.
// - State/UI: loading, empty, error/retry, refresh, load-more failure/retry,
//   farm switching with stale-response isolation, and expandable details.
// - Navigation: tap the entry, retain Balance/Cycles routes, and never pass a
//   group/period ID to a cycle workspace. Add tests when those seams exist.
