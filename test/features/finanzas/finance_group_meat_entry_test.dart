import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:rancho/core/theme/app_theme.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/ciclos/domain/cycle_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_repository.dart';
import 'package:rancho/features/ciclos/presentation/providers/cycle_providers.dart';
import 'package:rancho/features/finanzas/domain/repositories/finances_repository.dart';
import 'package:rancho/features/finanzas/presentation/providers/finances_providers.dart';
import 'package:rancho/features/finanzas/presentation/providers/group_economics_providers.dart';
import 'package:rancho/features/finanzas/presentation/screens/finances_screen.dart';
import 'package:rancho/features/finanzas/presentation/screens/group_economics_screen.dart';
import 'package:rancho/features/model/grupo/grupo.dart';
import 'package:rancho/l10n/app_localizations.dart';

import 'fixtures/group_economics_fixtures.dart';

void main() {
  testWidgets(
    'Balance shows physical inventory and creation invalidation without navigation',
    (tester) async {
      final finances = MockFinancesRepository();
      final economics = MockEconomicsRepository();
      var inventory = const [
        Grupo(
          id: groupId,
          granjaId: 'farm-1',
          tipoAnimalId: 'type-1',
          nombre: 'rebaño 2',
        ),
      ];
      when(
        () => finances.getBreakEvenPoints('farm-1'),
      ).thenAnswer((_) async => const []);
      when(() => economics.getAccess('farm-1')).thenAnswer(
        (_) async => const EconomicsV2FarmAccess(
          farmId: 'farm-1',
          enabled: true,
          role: 'owner',
          canEdit: true,
        ),
      );
      when(
        () => economics.getCycleSummaries('farm-1'),
      ).thenAnswer((_) async => const []);
      final container = ProviderContainer.test(
        overrides: [
          financesRepositoryProvider.overrideWithValue(finances),
          economicsV2RepositoryProvider.overrideWithValue(economics),
          groupEconomicsRepositoryProvider.overrideWithValue(
            EmptyGroupRepository(),
          ),
          gruposProvider('farm-1').overrideWith((ref) async => inventory),
          cycleAccessProvider(
            'farm-1',
          ).overrideWithValue(const AsyncData(CycleAccess(CycleRole.owner))),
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
      expect(tester.takeException(), isNull);
      expect(find.byType(FinancesScreen), findsOneWidget);
      expect(
        find.text('rebaño 2'),
        findsOneWidget,
        reason:
            'A physical group must be visible in main Balance without an economic period or navigation.',
      );
      expect(find.byType(GroupEconomicsScreen), findsNothing);
      expect(find.text(r'$0.00'), findsNothing);
      expect(
        find.byKey(const ValueKey(AppWidgetKeys.financeEmpty)),
        findsNothing,
      );

      inventory = [
        ...inventory,
        const Grupo(
          id: closedPeriodId,
          granjaId: 'farm-1',
          tipoAnimalId: 'type-1',
          nombre: 'New physical group',
        ),
      ];
      // This is the same farm-family invalidation issued by NuevoGrupo._submit.
      container.invalidate(gruposProvider('farm-1'));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(find.text('New physical group'), findsOneWidget);
      expect(find.text('rebaño 2'), findsOneWidget);
      expect(find.byType(GroupEconomicsScreen), findsNothing);
      expect(
        find.byKey(const ValueKey(AppWidgetKeys.financeCyclesTab)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}

class MockFinancesRepository extends Mock implements FinancesRepository {}

class MockEconomicsRepository extends Mock implements EconomicsV2Repository {}
