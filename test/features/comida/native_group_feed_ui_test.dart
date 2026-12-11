import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/animales/group_meat_providers.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:rancho/features/comida/comida_models.dart';
import 'package:rancho/features/comida/comida_provider.dart';
import 'package:rancho/features/comida/comida_repository.dart';
import 'package:rancho/features/comida/comida_screen.dart';
import 'package:rancho/features/comida/group_feed_operation.dart';
import 'package:rancho/features/comida/forms/mixture_form_sheet.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/model/catalogoItem/catalogo_item.dart';
import 'package:rancho/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../finanzas/fixtures/group_economics_fixtures.dart';
import 'native_group_feed_test.dart' show feedId, feedContext;

void main() {
  testWidgets(
    'ambiguous live periods refuse submission without offering a destination choice',
    (tester) async {
      final native = _Native()..ambiguous = true;
      final legacy = _Food();
      await _mount(tester, native, legacy);
      await tester.tap(find.byKey(const ValueKey('comida-fab-mixtures')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mixture-group-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('rebaño 2').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('mixture-ingredient-count-field')),
          matching: find.byType(TextFormField),
        ),
        '1',
      );
      await tester.ensureVisible(find.text('Continuar'));
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey(AppWidgetKeys.groupFoodPeriod(groupId))),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('mixture-quantity-field')),
        findsNothing,
      );
      expect(legacy.writes, isEmpty);
      expect(native.writes, isEmpty);
      expect(find.textContaining('La operación fue rechazada'), findsOneWidget);
    },
  );

  testWidgets(
    'authorization failure during classification cannot open a legacy create form',
    (tester) async {
      final native = _Native()..deny = true;
      final legacy = _Food();
      await _mount(tester, native, legacy);
      await tester.tap(find.byKey(const ValueKey('comida-fab-mixtures')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mixture-form-sheet')), findsNothing);
      expect(legacy.writes, isEmpty);
      expect(find.textContaining('PRIVATE'), findsNothing);
      await tester.tap(find.byTooltip('Editar mezcla'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mixture-form-sheet')), findsNothing);
      expect(legacy.writes, isEmpty);
    },
  );
  testWidgets(
    'unique live period is automatic and creates one exactly bound mixture',
    (tester) async {
      final native = _Native();
      final legacy = _Food();
      await _mount(tester, native, legacy);
      await tester.tap(find.byKey(const ValueKey('comida-fab-mixtures')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mixture-group-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('rebaño 2').last);
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey(AppWidgetKeys.groupFoodPeriod(groupId))),
        findsNothing,
      );
      expect(find.textContaining('Sin captura'), findsNothing);
      expect(find.textContaining('Carne B'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('mixture-ingredient-count-field')),
          matching: find.byType(TextFormField),
        ),
        '1',
      );
      await tester.ensureVisible(find.text('Continuar'));
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('category-dropdown-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Maíz').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('mixture-quantity-field')),
        '2.75',
      );
      await tester.enterText(
        find.byKey(const ValueKey('mixture-price-field')),
        '31.125',
      );
      await tester.ensureVisible(find.text('Guardar'));
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(native.writes, hasLength(1));
      expect(native.writes.single.rpc, 'crear_mezcla_grupo_v1');
      expect(native.writes.single.params['p_period_id'], closedPeriodId);
      expect(native.writes.single.farmId, groupFarmId);
      expect(native.writes.single.params['p_granja_id'], groupFarmId);
      expect(native.writes.single.params['p_grupo_id'], groupId);
      expect((native.writes.single.params['p_ingredientes'] as List).single, {
        'categoria_id': groupSnapshotId,
        'cantidad_kg': 2.75,
        'costo_total': 31.125,
      });
      expect(legacy.writes, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'group changes derive a fresh target; zero periods keep legacy food',
    (tester) async {
      for (final targetGroup in [otherGroupFarmId, groupSnapshotId]) {
        final native = _Native();
        final legacy = _Food();
        await _mount(tester, native, legacy);
        await tester.tap(find.byKey(const ValueKey('comida-fab-mixtures')));
        await tester.pumpAndSettle();
        await _selectGroup(tester, 'rebaño 2');
        await _selectGroup(tester, 'otro grupo');
        await _selectGroup(tester, 'rebaño 2');
        await _selectGroup(
          tester,
          targetGroup == otherGroupFarmId ? 'otro grupo' : 'postura',
        );
        expect(find.textContaining('Sin captura'), findsNothing);
        expect(find.byType(DropdownButtonFormField<String>), findsNothing);
        await _finishCreate(tester);
        if (targetGroup == otherGroupFarmId) {
          expect(native.writes.single.params['p_period_id'], openPeriodId);
          expect(native.writes.single.params['p_grupo_id'], otherGroupFarmId);
          expect(legacy.writes, isEmpty);
        } else {
          expect(native.writes, isEmpty);
          expect(legacy.writes, ['create']);
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets(
    'uncertain create retries identical payload before target revalidation',
    (tester) async {
      final native = _Native()..failNext = true;
      final legacy = _Food();
      await _mount(tester, native, legacy);
      await tester.tap(find.byKey(const ValueKey('comida-fab-mixtures')));
      await tester.pumpAndSettle();
      await _selectGroup(tester, 'rebaño 2');
      await _finishCreate(tester);
      expect(native.writes, hasLength(1));
      final sheet = tester.widget<MixtureFormSheet>(
        find.byType(MixtureFormSheet),
      );
      // Simulate a stale or replaced catalog while the operation is uncertain.
      sheet.periods.clear();
      sheet.purposeLabels.clear();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(native.writes, hasLength(2));
      expect(identical(native.writes.first, native.writes.last), isTrue);
      expect(native.writes.first.params['p_period_id'], closedPeriodId);
      expect(legacy.writes, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cold null-header capture edits and deletes with fresh allocation clocks; uncertain retry is frozen',
    (tester) async {
      final native = _Native()..failNext = true;
      final legacy = _Food();
      await _mount(tester, native, legacy);
      await tester.tap(find.byTooltip('Editar mezcla'));
      await tester.pumpAndSettle();
      expect(native.reads, 1);
      final groupField = tester.widget<DropdownButton<String>>(
        find.byKey(const ValueKey('mixture-group-dropdown')),
      );
      expect(groupField.onChanged, isNull);
      await tester.ensureVisible(find.text('Continuar'));
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('31.125'), findsOneWidget);
      await tester.ensureVisible(find.text('Guardar'));
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(native.writes, hasLength(1));
      expect(find.textContaining('PRIVATE'), findsNothing);
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(native.writes, hasLength(2));
      expect(identical(native.writes[0], native.writes[1]), isTrue);
      expect(native.reads, 1);
      expect(
        native.writes.first.params['p_expected_updated_at'],
        '2026-12-04T11:00:00.123456Z',
      );
      await tester.tap(find.byTooltip('Eliminar mezcla'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();
      expect(native.reads, 2);
      expect(native.writes.last.rpc, 'eliminar_mezcla_grupo_v1');
      expect(
        native.writes.last.params['p_expected_updated_at'],
        '2026-12-04T12:00:00.123456Z',
      );
      expect(legacy.writes, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'closed captured food refuses both edits and deletes without a writer call',
    (tester) async {
      final native = _Native()..closed = true;
      final legacy = _Food();
      await _mount(tester, native, legacy);
      await tester.tap(find.byTooltip('Editar mezcla'));
      await tester.pumpAndSettle();
      expect(find.textContaining('historial de solo lectura'), findsOneWidget);
      await tester.tap(find.byTooltip('Eliminar mezcla'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();
      expect(native.writes, isEmpty);
      expect(legacy.writes, isEmpty);
    },
  );
}

Future<void> _selectGroup(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(const ValueKey('mixture-group-dropdown')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> _finishCreate(WidgetTester tester) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(const ValueKey('mixture-ingredient-count-field')),
      matching: find.byType(TextFormField),
    ),
    '1',
  );
  await tester.ensureVisible(find.text('Continuar'));
  await tester.tap(find.text('Continuar'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('category-dropdown-0')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Maíz').last);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('mixture-quantity-field')),
    '2',
  );
  await tester.enterText(
    find.byKey(const ValueKey('mixture-price-field')),
    '3',
  );
  await tester.ensureVisible(find.text('Guardar'));
  await tester.tap(find.text('Guardar'));
  await tester.pumpAndSettle();
}

Future<void> _mount(WidgetTester tester, _Native native, _Food legacy) async {
  final container = ProviderContainer.test(
    overrides: [
      comidaRepositoryProvider.overrideWithValue(legacy),
      groupMeatRepositoryProvider.overrideWithValue(native),
      propositosProvider(groupFarmId).overrideWith(
        (ref) async => const [
          CatalogoItem(
            id: '77777777-7777-4777-8777-777777777777',
            nombre: 'Carne A',
            calculationCode: 'carne',
          ),
          CatalogoItem(
            id: groupSnapshotId,
            nombre: 'Carne B',
            calculationCode: 'carne',
          ),
        ],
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
        home: const ComidaScreen(granjaId: groupFarmId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Native extends Fake implements GroupMeatRepository {
  int reads = 0;
  bool closed = false;
  bool failNext = false;
  bool deny = false;
  bool ambiguous = false;
  final writes = <GroupFeedOperation>[];
  @override
  Future<List<GroupEconomicsPeriod>> periods(String farmId) async {
    if (deny) throw const PostgrestException(message: 'PRIVATE', code: '42501');
    final first = groupPage().items.single;
    return [
      if (ambiguous) first,
      GroupEconomicsPeriod(
        periodId: openPeriodId,
        farmId: farmId,
        groupId: otherGroupFarmId,
        groupName: 'otro grupo',
        purposeId: groupSnapshotId,
        startsOn: first.startsOn,
        closedOn: null,
        source: GroupMetricsSource.live,
        metricsVersion: first.metricsVersion,
        snapshotId: null,
        metrics: first.metrics,
      ),
      GroupEconomicsPeriod(
        periodId: closedPeriodId,
        farmId: farmId,
        groupId: groupId,
        groupName: first.groupName,
        purposeId: groupSnapshotId,
        startsOn: first.startsOn,
        closedOn: null,
        source: GroupMetricsSource.live,
        metricsVersion: first.metricsVersion,
        snapshotId: null,
        metrics: first.metrics,
      ),
    ];
  }

  @override
  Future<GroupFeedEditContext> feedContext(
    String farmId,
    String mixtureId,
  ) async {
    reads++;
    if (deny) throw const PostgrestException(message: 'PRIVATE', code: '42501');
    final json = feedContextJson();
    return GroupFeedEditContext.decode(json, farmId, mixtureId);
  }

  Map<String, Object?> feedContextJson() {
    final json = feedContextFixture(closed: closed);
    (json['assignment'] as Map)['updated_at'] =
        '2026-12-04T${10 + reads}:00:00.123456Z';
    return json;
  }

  @override
  Future<void> writeFeed(GroupFeedOperation request) async {
    writes.add(request);
    if (failNext) {
      failNext = false;
      throw const PostgrestException(message: 'PRIVATE', code: '503');
    }
  }
}

Map<String, Object?> feedContextFixture({bool closed = false}) =>
    feedContext(closed: closed);

class _Food extends Fake implements ComidaRepository {
  final writes = <String>[];
  @override
  Future<FoodAccess> getAccess(String farmId) async =>
      const FoodAccess(canEdit: true);
  @override
  Future<List<FoodCategory>> getCategories(String farmId) async => const [
    FoodCategory(id: groupSnapshotId, name: 'Maíz', isActive: true),
  ];
  @override
  Future<List<FoodGroup>> getGroups(String farmId) async => const [
    FoodGroup(id: groupId, name: 'rebaño 2'),
    FoodGroup(id: otherGroupFarmId, name: 'otro grupo'),
    FoodGroup(id: groupSnapshotId, name: 'postura'),
  ];
  @override
  Future<List<FoodMixture>> getMixtures(String farmId) async => [
    FoodMixture(
      id: feedId,
      farmId: farmId,
      groupId: groupId,
      groupName: 'rebaño 2',
      startDate: DateTime(2026, 9, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
      meatExempt: true,
      ingredients: const [
        MixtureIngredient(
          id: groupSnapshotId,
          foodId: closedPeriodId,
          categoryId: groupSnapshotId,
          categoryName: 'Maíz',
          categoryIsActive: true,
          quantityKg: 1,
          totalCost: 2,
        ),
      ],
    ),
  ];
  @override
  Future<void> createMixture(MixtureInput input) async {
    writes.add('create');
  }

  @override
  Future<void> updateMixture({
    required String mixtureId,
    required MixtureInput input,
  }) async {
    writes.add('update');
  }

  @override
  Future<void> deleteMixture({
    required String farmId,
    required String mixtureId,
  }) async {
    writes.add('delete');
  }
}
