import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/core/theme/app_theme.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/finanzas/presentation/widgets/meat_break_even_card.dart';
import 'package:rancho/l10n/app_localizations.dart';

import 'fixtures/group_economics_fixtures.dart';

void main() {
  testWidgets(
    'native period uses the existing visual card and genuine ledger lines',
    (tester) async {
      final period = groupPage(closed: true).items.single;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Builder(
                builder: (context) {
                  return MeatBreakEvenCard(
                    data: MeatBreakEvenCardDataMapper.mapGroupPeriod(
                      period: period,
                      groupName: 'rebaño 2',
                      today: DateTime(2026, 12, 4),
                      l10n: AppLocalizations.of(context),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      expect(find.byType(MeatBreakEvenRing), findsOneWidget);
      expect(find.text('Engorda · rebaño 2'), findsOneWidget);
      expect(find.text(r'-$18.75'), findsOneWidget);
      expect(find.text(r'$200'), findsOneWidget);
      expect(find.text(r'$125'), findsOneWidget);
      expect(find.text(r'$325'), findsOneWidget);
      expect(find.text(r'$250'), findsOneWidget);
      expect(find.textContaining('5 kg de venta'), findsOneWidget);
      expect(find.textContaining(groupId), findsNothing);
      expect(find.textContaining(closedPeriodId), findsNothing);
      expect(find.textContaining('31 días'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'native adapter preserves null metrics rather than inventing zero',
    () async {
      final original = groupPage().items.single;
      final period = GroupEconomicsPeriod(
        periodId: original.periodId,
        farmId: original.farmId,
        groupId: original.groupId,
        groupName: original.groupName,
        purposeId: original.purposeId,
        startsOn: original.startsOn,
        closedOn: null,
        source: original.source,
        metricsVersion: original.metricsVersion,
        snapshotId: null,
        metrics: const {},
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('es'));
      final data = MeatBreakEvenCardDataMapper.mapGroupPeriod(
        period: period,
        groupName: 'rebaño 2',
        today: DateTime(2026, 9, 2),
        l10n: l10n,
      );
      expect(data.resultValue, l10n.financeMeatBreakEvenUnavailable);
      expect(data.feedValue, l10n.financeMeatBreakEvenUnavailable);
      expect(data.extrasValue, l10n.financeMeatBreakEvenUnavailable);
      expect(data.totalCostValue, l10n.financeMeatBreakEvenUnavailable);
      expect(data.revenueValue, l10n.financeMeatBreakEvenUnavailable);
    },
  );
}
