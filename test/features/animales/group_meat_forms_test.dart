import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/animales/animales_repository.dart'
    show NoGroupOverview, AnimalesRepository;
import 'package:rancho/features/model/animal/nuevo_ejemplar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rancho/features/comida/comida_provider.dart';
import 'package:rancho/features/finanzas/domain/entities/finance_expense.dart';
import 'package:rancho/features/finanzas/presentation/providers/finances_providers.dart';
import 'package:rancho/features/animales/group_meat_admission.dart';
import 'package:rancho/features/animales/group_meat_baseline.dart';
import 'package:rancho/features/animales/group_meat_baseline_sheet.dart';
import 'package:rancho/features/animales/group_meat_providers.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:rancho/features/model/altaAnimales/animal_registration_sheet.dart';
import 'package:rancho/features/model/catalogoItem/catalogo_item.dart';
import 'package:rancho/features/model/grupo/grupo.dart';
import 'package:rancho/features/model/tipoAnimal/tipoAnimal.dart';
import 'package:rancho/l10n/app_localizations.dart';
import 'package:rancho/features/ciclos/domain/cycle_models.dart';
import 'package:rancho/features/ciclos/presentation/providers/cycle_providers.dart';
import 'package:rancho/features/finanzas/presentation/providers/group_economics_providers.dart';
import 'package:rancho/features/finanzas/presentation/screens/finance_physical_groups_section.dart';

import '../finanzas/fixtures/group_economics_fixtures.dart';

const _purpose = '77777777-7777-4777-8777-777777777777';
const _globalPurpose = '88888888-8888-4888-8888-888888888888';
const _group = Grupo(
  id: groupId,
  granjaId: groupFarmId,
  tipoAnimalId: groupSnapshotId,
  nombre: 'rebaño 2',
);

void main() {
  for (final individual in [false, true]) {
    testWidgets(
      'global exact purpose ID survives ${individual ? 'individual' : 'normal'} admission and 503 catalog invalidation',
      (tester) async {
        final repository = _Repository()
          ..offerGlobalPurpose = true
          ..failAdmission = true;
        if (individual) {
          await _individual(tester, repository, '100');
        } else {
          await _normalAdmission(tester, repository, purposeId: _globalPurpose);
        }
        expect(repository.admissions, hasLength(1));
        final original = repository.admissions.single;
        expect(original.animals, hasLength(individual ? 1 : 3));
        for (final child in original.animals) {
          expect(child['proposito_id'], _globalPurpose);
          expect(child['proposito_id'], isNot(_purpose));
        }
        final payload = original.toRpcParams();
        repository
          ..purposeCode = 'postura'
          ..failAdmission = false;
        ProviderScope.containerOf(
          tester.element(
            find.byType(individual ? NuevoEjemplar : AnimalRegistrationSheet),
          ),
        ).invalidate(propositosProvider(groupFarmId));
        await tester.pumpAndSettle();
        final submit = individual
            ? find.byType(ElevatedButton)
            : find.widgetWithText(FilledButton, 'Registrar alta múltiple');
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(repository.admissions, hasLength(2));
        expect(repository.admissions.last, same(original));
        expect(repository.admissions.last.operationId, original.operationId);
        expect(repository.admissions.last.toRpcParams(), payload);
        expect(repository.legacyAdds, 0);
        expect(repository.baselines, isEmpty);
        expect(repository.baselineReads, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final individual in [false, true]) {
    for (final failure in ['42501', '503', 'receipt']) {
      testWidgets(
        '${individual ? 'individual' : 'normal'} admission classifies $failure without legacy fallback',
        (tester) async {
          final confirmed = failure == '42501';
          final repository = _Repository()
            ..admissionError = failure == 'receipt'
                ? const FormatException('PRIVATE invalid receipt')
                : PostgrestException(
                    message: 'PRIVATE rejection',
                    code: failure,
                  );
          if (individual) {
            await _individual(tester, repository, '100');
          } else {
            await _normalAdmission(tester, repository);
          }
          expect(repository.admissions, hasLength(1));
          final original = repository.admissions.single;
          expect(find.textContaining('PRIVATE'), findsNothing);
          expect(
            find.textContaining('No tienes acceso'),
            confirmed ? findsOneWidget : findsNothing,
          );
          expect(
            find.textContaining('No se pudo confirmar'),
            confirmed ? findsNothing : findsOneWidget,
          );
          if (individual) {
            expect(
              tester
                  .widget<AbsorbPointer>(
                    find.byWidgetPredicate(
                      (w) => w is AbsorbPointer && w.child is Column,
                    ),
                  )
                  .absorbing,
              !confirmed,
            );
          } else {
            expect(
              tester
                  .widget<IgnorePointer>(
                    find.byWidgetPredicate(
                      (w) => w is IgnorePointer && w.child is Column,
                    ),
                  )
                  .ignoring,
              !confirmed,
            );
            expect(
              find.textContaining('Hay un envío pendiente'),
              confirmed ? findsNothing : findsOneWidget,
            );
          }
          final cost = individual
              ? find.widgetWithText(TextFormField, r'$ 0.00')
              : find.byKey(const Key('animal-cost-field'));
          if (confirmed) {
            await tester.ensureVisible(cost);
            await tester.enterText(cost, '201');
          }
          final submit = individual
              ? find.byType(ElevatedButton)
              : find.widgetWithText(FilledButton, 'Registrar alta múltiple');
          await tester.ensureVisible(submit);
          await tester.tap(submit);
          await tester.pumpAndSettle();
          expect(repository.admissions, hasLength(2));
          final retried = repository.admissions.last;
          if (confirmed) {
            expect(retried.operationId, isNot(original.operationId));
            expect(
              individual
                  ? retried.animals.single['costo_adquisicion']
                  : retried.totalCost,
              '201',
            );
          } else {
            expect(retried, same(original));
            expect(retried.toRpcParams(), original.toRpcParams());
          }
          expect(repository.legacyAdds, 0);
          expect(repository.baselines, isEmpty);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final purpose in ['carne', 'postura']) {
    testWidgets(
      'individual $purpose creation uses its authorized writer and freezes uncertain admission',
      (tester) async {
        final repository = _Repository()
          ..purposeCode = purpose
          ..failAdmission = purpose == 'carne';
        await _individual(tester, repository, '200.123456789012345678901');
        if (purpose == 'postura') {
          expect(repository.legacyAdds, 1);
          expect(repository.admissions, isEmpty);
          return;
        }
        expect(repository.admissions, hasLength(1));
        final request = repository.admissions.single;
        expect(
          request.animals.single['costo_adquisicion'],
          '200.123456789012345678901',
        );
        expect(request.animals.single['brazalete'], 24);
        expect(request.groupId, groupId);
        repository.failAdmission = false;
        repository.purposeCode = 'postura';
        ProviderScope.containerOf(
          tester.element(find.byType(NuevoEjemplar)),
        ).invalidate(propositosProvider(groupFarmId));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<AbsorbPointer>(
                find.byWidgetPredicate(
                  (w) => w is AbsorbPointer && w.child is Column,
                ),
              )
              .absorbing,
          isTrue,
        );
        await tester.ensureVisible(find.byType(ElevatedButton));
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        expect(repository.admissions.last, same(request));
        expect(repository.admissions, hasLength(2));
        expect(repository.legacyAdds, 0);
      },
    );
  }
  for (final cost in ['', '0', 'baseline']) {
    testWidgets(
      'individual native admission handles ${cost.isEmpty ? 'unknown cost' : cost} without legacy fallback',
      (tester) async {
        final repository = _Repository()..baselineRequired = cost == 'baseline';
        await _individual(
          tester,
          repository,
          cost == 'baseline' ? '200' : cost,
        );
        expect(repository.legacyAdds, 0);
        expect(repository.admissions, hasLength(cost.isEmpty ? 0 : 1));
        if (cost == 'baseline') {
          expect(find.textContaining('Activa primero'), findsOneWidget);
        }
        if (cost.isEmpty) {
          expect(find.textContaining('Un costo desconocido'), findsOneWidget);
        }
        if (cost == '0') {
          expect(
            repository.admissions.single.animals.single['costo_adquisicion'],
            '0',
          );
        }
      },
    );
  }
  test(
    'successful native write refreshes inventory, counts, food, expenses and periods in the same farm',
    () async {
      final repository = _Repository();
      final economics = PendingGroupRepository();
      final reads = <String, int>{};
      Future<T> counted<T>(String name, T value) async {
        reads.update(name, (count) => count + 1, ifAbsent: () => 1);
        return value;
      }

      final container = ProviderContainer.test(
        overrides: [
          groupMeatRepositoryProvider.overrideWithValue(repository),
          groupEconomicsRepositoryProvider.overrideWithValue(economics),
          gruposProvider(
            groupFarmId,
          ).overrideWith((ref) => counted('groups', const [_group])),
          gruposProvider(
            otherGroupFarmId,
          ).overrideWith((ref) => counted('otherFarm', const <Grupo>[])),
          animalesProvider(
            groupFarmId,
          ).overrideWith((ref) => counted('animals', [])),
          bajasAnimalesProvider(
            groupFarmId,
          ).overrideWith((ref) => counted('exits', [])),
          conteosGruposProvider(
            groupFarmId,
          ).overrideWith((ref) => counted('counts', <String, GrupoConteo>{})),
          noGroupOverviewProvider(groupFarmId).overrideWith(
            (ref) => counted(
              'ungrouped',
              const NoGroupOverview(
                activeCount: 0,
                inactiveCount: 0,
                latestAltas: [],
              ),
            ),
          ),
          foodGroupsProvider(
            groupFarmId,
          ).overrideWith((ref) => counted('foodGroups', [])),
          foodMixturesProvider(
            groupFarmId,
          ).overrideWith((ref) => counted('food', [])),
          financeExpensesProvider(groupFarmId).overrideWith(
            (ref) => counted(
              'expenses',
              const FinanceExpensesSnapshot(
                farmId: groupFarmId,
                role: 'editor',
                canEdit: true,
                targets: [],
                expenses: [],
              ),
            ),
          ),
        ],
      );
      container.listen(gruposProvider(groupFarmId), (_, _) {});
      container.listen(gruposProvider(otherGroupFarmId), (_, _) {});
      container.listen(animalesProvider(groupFarmId), (_, _) {});
      container.listen(bajasAnimalesProvider(groupFarmId), (_, _) {});
      container.listen(conteosGruposProvider(groupFarmId), (_, _) {});
      container.listen(noGroupOverviewProvider(groupFarmId), (_, _) {});
      container.listen(foodGroupsProvider(groupFarmId), (_, _) {});
      container.listen(foodMixturesProvider(groupFarmId), (_, _) {});
      container.listen(financeExpensesProvider(groupFarmId), (_, _) {});
      container.listen(groupEconomicsListProvider(groupFarmId), (_, _) {});
      container.listen(groupMeatMutationProvider(groupFarmId), (_, _) {});
      economics.pending.single.complete(groupPage());
      await Future.wait([
        container.read(gruposProvider(groupFarmId).future),
        container.read(gruposProvider(otherGroupFarmId).future),
        container.read(animalesProvider(groupFarmId).future),
        container.read(bajasAnimalesProvider(groupFarmId).future),
        container.read(conteosGruposProvider(groupFarmId).future),
        container.read(noGroupOverviewProvider(groupFarmId).future),
        container.read(foodGroupsProvider(groupFarmId).future),
        container.read(foodMixturesProvider(groupFarmId).future),
        container.read(financeExpensesProvider(groupFarmId).future),
        container.read(groupEconomicsListProvider(groupFarmId).future),
        container.read(groupMeatMutationProvider(groupFarmId).future),
      ]);
      final request = GroupMeatAdmission.create(
        farmId: groupFarmId,
        groupId: groupId,
        typeId: groupSnapshotId,
        purposeId: _purpose,
        acquisitionTypeId: openPeriodId,
        acquiredOn: DateTime(2026, 9, 1),
        quantity: 1,
        totalCost: '0',
      );
      await container
          .read(groupMeatMutationProvider(groupFarmId).notifier)
          .admit(request);
      await Future.wait([
        container.read(gruposProvider(groupFarmId).future),
        container.read(animalesProvider(groupFarmId).future),
        container.read(bajasAnimalesProvider(groupFarmId).future),
        container.read(conteosGruposProvider(groupFarmId).future),
        container.read(noGroupOverviewProvider(groupFarmId).future),
        container.read(foodGroupsProvider(groupFarmId).future),
        container.read(foodMixturesProvider(groupFarmId).future),
        container.read(financeExpensesProvider(groupFarmId).future),
      ]);
      final refreshed = container.read(
        groupEconomicsListProvider(groupFarmId).future,
      );
      expect(economics.requests, hasLength(2));
      expect(economics.requests.last.cursor, isNull);
      economics.pending.last.complete(groupPage());
      await refreshed;
      expect(reads, {
        'groups': 2,
        'otherFarm': 1,
        'animals': 2,
        'exits': 2,
        'counts': 2,
        'ungrouped': 2,
        'foodGroups': 2,
        'food': 2,
        'expenses': 2,
      });
    },
  );
  testWidgets(
    'main physical group exposes explicit baseline action without automatic activation',
    (tester) async {
      final repository = _Repository();
      await _mount(
        tester,
        repository,
        const SingleChildScrollView(
          child: FinancePhysicalGroupsSection(
            farmId: groupFarmId,
            inventory: AsyncData([_group]),
          ),
        ),
      );
      expect(repository.baselines, isEmpty);
      await tester.tap(
        find.byKey(ValueKey(AppWidgetKeys.groupMeatBaselineAction(groupId))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(GroupMeatBaselineSheet), findsOneWidget);
      expect(repository.baselineReads, 0);
      expect(repository.baselines, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'pending native mutation cannot issue a duplicate writer call',
    () async {
      final pending = Completer<GroupMeatAdmissionReceipt>();
      final repository = _Repository()..pendingAdmission = pending;
      final container = ProviderContainer.test(
        overrides: [groupMeatRepositoryProvider.overrideWithValue(repository)],
      );
      container.listen(groupMeatMutationProvider(groupFarmId), (_, _) {});
      await container.read(groupMeatMutationProvider(groupFarmId).future);
      final request = GroupMeatAdmission.create(
        farmId: groupFarmId,
        groupId: groupId,
        typeId: groupSnapshotId,
        purposeId: _purpose,
        acquisitionTypeId: openPeriodId,
        acquiredOn: DateTime(2026, 9, 1),
        quantity: 1,
        totalCost: '0',
      );
      final notifier = container.read(
        groupMeatMutationProvider(groupFarmId).notifier,
      );
      final first = notifier.admit(request);
      await expectLater(notifier.admit(request), throwsStateError);
      expect(repository.admissions, hasLength(1));
      pending.complete(
        GroupMeatAdmissionReceipt(
          altaId: groupSnapshotId,
          periodId: openPeriodId,
          effectiveOn: DateTime(2026, 12, 4),
          replayed: false,
        ),
      );
      await first;
      expect(repository.admissions, hasLength(1));
    },
  );
  testWidgets(
    'normal admission form calls atomic native writer and retains IDs on uncertain retry',
    (tester) async {
      final repository = _Repository()..failAdmission = true;
      await _mount(
        tester,
        repository,
        const AnimalRegistrationSheet(
          granjaId: groupFarmId,
          isDark: false,
          initialQuantity: 3,
        ),
      );
      await _select(
        tester,
        'animal-group-dropdown',
        'animal-group-option-$groupId',
      );
      await _select(
        tester,
        'animal-purpose-dropdown',
        'animal-purpose-option-$_purpose',
      );
      await _select(
        tester,
        'animal-acquisition-dropdown',
        'animal-acquisition-option-$openPeriodId',
      );
      final cost = find.byKey(const Key('animal-cost-field'));
      await tester.ensureVisible(cost);
      await tester.enterText(cost, '100');
      final submit = find.widgetWithText(
        FilledButton,
        'Registrar alta múltiple',
      );
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repository.admissions, hasLength(1));
      expect(find.textContaining('PRIVATE'), findsNothing);
      expect(find.textContaining('Hay un envío pendiente'), findsOneWidget);
      repository.failAdmission = false;
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repository.admissions, hasLength(2));
      expect(
        identical(repository.admissions.first, repository.admissions.last),
        isTrue,
      );
      expect(repository.admissions.first.animals, hasLength(3));
      expect(repository.baselines, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'baseline is explicit, requires unknown cost and preserves known exact read-only text',
    (tester) async {
      final repository = _Repository();
      await _mount(
        tester,
        repository,
        const GroupMeatBaselineSheet(group: _group),
      );
      expect(repository.baselines, isEmpty);
      expect(repository.baselineReads, 0);
      final purpose = find.byKey(
        const ValueKey(AppWidgetKeys.groupMeatBaselinePurpose),
      );
      await tester.tap(purpose);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carne seleccionada').last);
      await tester.pumpAndSettle();
      expect(repository.baselineReads, 1);
      expect(repository.baselines, isEmpty);
      final known = find.byKey(
        ValueKey(AppWidgetKeys.groupMeatBaselineCost(openPeriodId)),
      );
      final unknown = find.byKey(
        ValueKey(AppWidgetKeys.groupMeatBaselineCost(groupSnapshotId)),
      );
      expect(
        tester
            .widget<EditableText>(
              find.descendant(of: known, matching: find.byType(EditableText)),
            )
            .readOnly,
        isTrue,
      );
      expect(find.text('200.123456789012345678901'), findsOneWidget);
      final submit = find.byKey(
        const ValueKey(AppWidgetKeys.groupMeatBaselineSubmit),
      );
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repository.baselines, isEmpty);
      await tester.ensureVisible(unknown);
      await tester.enterText(unknown, '0');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repository.baselines, hasLength(1));
      expect(repository.baselines.single.costs, [
        {
          'animal_id': openPeriodId,
          'costo_adquisicion': '200.123456789012345678901',
        },
        {'animal_id': groupSnapshotId, 'costo_adquisicion': '0'},
      ]);
      expect(repository.admissions, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'mutation refuses cross-farm request before repository access',
    () async {
      final repository = _Repository();
      final container = ProviderContainer.test(
        overrides: [groupMeatRepositoryProvider.overrideWithValue(repository)],
      );
      await container.read(groupMeatMutationProvider(otherGroupFarmId).future);
      final request = GroupMeatAdmission.create(
        farmId: groupFarmId,
        groupId: groupId,
        typeId: groupSnapshotId,
        purposeId: _purpose,
        acquisitionTypeId: openPeriodId,
        acquiredOn: DateTime(2026, 9, 1),
        quantity: 1,
        totalCost: '0',
      );
      await expectLater(
        container
            .read(groupMeatMutationProvider(otherGroupFarmId).notifier)
            .admit(request),
        throwsArgumentError,
      );
      expect(repository.admissions, isEmpty);
    },
  );
}

Future<void> _select(
  WidgetTester tester,
  String dropdown,
  String option,
) async {
  final field = find.byKey(Key(dropdown));
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  final optionFinder = find.byKey(Key(option));
  await tester.ensureVisible(optionFinder);
  await tester.tap(
    find.descendant(of: optionFinder, matching: find.byType(Text)).last,
  );
  await tester.pumpAndSettle();
}

Future<void> _individual(
  WidgetTester tester,
  _Repository repository,
  String cost,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1800);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await _mount(
    tester,
    repository,
    const NuevoEjemplar(
      granjaId: groupFarmId,
      isDark: false,
      tipoAnimalIdInicial: groupSnapshotId,
    ),
  );
  for (final choice in [
    ('Sin grupo', 'rebaño 2'),
    ('Selecciona un propósito', 'Carne seleccionada'),
    ('Selecciona una opción', 'Compra'),
  ]) {
    final field = find
        .ancestor(
          of: find.text(choice.$1).last,
          matching: find.byWidgetPredicate((w) => w is DropdownButtonFormField),
        )
        .first;
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice.$2).last);
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.widgetWithText(TextFormField, 'Ej. 24'), '24');
  await tester.enterText(find.widgetWithText(TextFormField, r'$ 0.00'), cost);
  await tester.ensureVisible(find.byType(ElevatedButton));
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
}

Future<void> _normalAdmission(
  WidgetTester tester,
  _Repository repository, {
  String purposeId = _purpose,
}) async {
  await _mount(
    tester,
    repository,
    const AnimalRegistrationSheet(
      granjaId: groupFarmId,
      isDark: false,
      initialQuantity: 3,
    ),
  );
  for (final choice in [
    ('group', groupId),
    ('purpose', purposeId),
    ('acquisition', openPeriodId),
  ]) {
    await _select(
      tester,
      'animal-${choice.$1}-dropdown',
      'animal-${choice.$1}-option-${choice.$2}',
    );
  }
  final cost = find.byKey(const Key('animal-cost-field'));
  await tester.ensureVisible(cost);
  await tester.enterText(cost, '100');
  final submit = find.widgetWithText(FilledButton, 'Registrar alta múltiple');
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

Future<void> _mount(
  WidgetTester tester,
  _Repository repository,
  Widget child,
) async {
  final container = ProviderContainer.test(
    overrides: [
      groupMeatRepositoryProvider.overrideWithValue(repository),
      animalesRepositoryProvider.overrideWithValue(repository),
      groupEconomicsRepositoryProvider.overrideWithValue(
        EmptyGroupRepository(),
      ),
      cycleAccessProvider(
        groupFarmId,
      ).overrideWithValue(const AsyncData(CycleAccess(CycleRole.editor))),
      tiposAnimalProvider(groupFarmId).overrideWith(
        (ref) async => const [
          TipoAnimal(
            id: groupSnapshotId,
            granjaId: groupFarmId,
            nombre: 'Ovinos',
            createdBy: 'user',
          ),
        ],
      ),
      gruposProvider(groupFarmId).overrideWith((ref) async => const [_group]),
      propositosProvider(groupFarmId).overrideWith(
        (ref) async => [
          CatalogoItem(
            id: _purpose,
            nombre: repository.offerGlobalPurpose
                ? 'Local MEAT'
                : 'Carne seleccionada',
            calculationCode: repository.purposeCode,
          ),
          if (repository.offerGlobalPurpose)
            CatalogoItem(
              id: _globalPurpose,
              nombre: 'Carne seleccionada',
              calculationCode: repository.purposeCode,
            ),
        ],
      ),
      tiposAdquisicionProvider(groupFarmId).overrideWith(
        (ref) async => const [CatalogoItem(id: openPeriodId, nombre: 'Compra')],
      ),
      availableBraceletsProvider(
        const BraceletAvailabilityQuery(
          granjaId: groupFarmId,
          tipoAnimalId: groupSnapshotId,
        ),
      ).overrideWith((ref) async => const [1, 2, 3]),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Repository extends Fake
    implements GroupMeatRepository, AnimalesRepository {
  String purposeCode = 'carne';
  bool offerGlobalPurpose = false;
  int legacyAdds = 0;
  bool baselineRequired = false;
  @override
  Future<void> addAnimal({
    required String granjaId,
    required String tipoAnimalId,
    String? grupoId,
    required int brazalete,
    required String propositoId,
    required String tipoAdquisicionId,
    required DateTime fechaAdquisicion,
    double? costoAdquisicion,
    String? notas,
  }) async {
    legacyAdds++;
  }

  final admissions = <GroupMeatAdmission>[];
  final baselines = <GroupMeatBaseline>[];
  bool failAdmission = false;
  Object? admissionError;
  Completer<GroupMeatAdmissionReceipt>? pendingAdmission;
  int baselineReads = 0;

  @override
  Future<GroupMeatAdmissionReceipt> admit(GroupMeatAdmission request) async {
    admissions.add(request);
    if (admissionError case final error?) throw error;
    if (pendingAdmission case final pending?) return pending.future;
    if (baselineRequired) throw const GroupMeatBaselineRequired();
    if (failAdmission) {
      throw const PostgrestException(
        message: 'PRIVATE transport details',
        code: '503',
      );
    }
    return GroupMeatAdmissionReceipt(
      altaId: groupSnapshotId,
      periodId: openPeriodId,
      effectiveOn: DateTime(2026, 12, 4),
      replayed: false,
    );
  }

  @override
  Future<List<GroupMeatBaselineAnimal>> baselineAnimals({
    required String farmId,
    required String groupId,
    required String purposeId,
  }) async {
    baselineReads++;
    return [
      GroupMeatBaselineAnimal(
        id: openPeriodId,
        farmId: farmId,
        groupId: groupId,
        purposeId: purposeId,
        bracelet: 7,
        knownCost: '200.123456789012345678901',
      ),
      GroupMeatBaselineAnimal(
        id: groupSnapshotId,
        farmId: farmId,
        groupId: groupId,
        purposeId: purposeId,
        bracelet: null,
        knownCost: null,
      ),
    ];
  }

  @override
  Future<GroupMeatBaselineReceipt> activateBaseline(
    GroupMeatBaseline request,
  ) async {
    baselines.add(request);
    return GroupMeatBaselineReceipt(
      periodId: openPeriodId,
      effectiveAt: DateTime.utc(2026, 12, 4),
      replayed: false,
    );
  }
}
