import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/animales/animales_repository.dart'
    show AnimalesRepository;
import 'package:rancho/features/animales/group_meat_providers.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:rancho/features/animales/group_meat_sale.dart';
import 'package:rancho/features/animales/registrar_baja_sheet.dart';
import 'package:rancho/features/animales/editar_baja_sheet.dart';
import 'package:rancho/features/model/bajaAnimal/baja_animal.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_repository.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_lifecycle_repository.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_lifecycle_models.dart';
import 'package:rancho/features/ciclos/presentation/providers/cycle_providers.dart';
import 'package:rancho/features/ciclos/presentation/screens/finance_cycle_animals_section.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/model/animal/animal.dart';
import 'package:rancho/features/model/bajaAnimal/registrar_baja_animales_input.dart';
import 'package:rancho/features/model/catalogoItem/catalogo_item.dart';
import 'package:rancho/features/model/tipoAnimal/tipoAnimal.dart';
import 'package:rancho/l10n/app_localizations.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../finanzas/fixtures/group_economics_fixtures.dart';

const saleAnimalId = '88888888-8888-4888-8888-888888888888';
const salePurposeId = '77777777-7777-4777-8777-777777777777';

void main() {
  testWidgets('native group filter keeps scope', (tester) async {
    final animals = SaleAnimals()
      ..extraAnimals = [
        Animal(
          id: 'outside-period',
          granjaId: groupFarmId,
          tipoAnimalId: 'type',
          grupoId: 'other-group',
          propositoId: salePurposeId,
          brazalete: 99,
          fechaAdquisicion: DateTime(2026, 9),
          activo: true,
          tipoNombre: 'Aves',
          grupoNombre: 'Outside group',
        ),
      ];
    await pumpSale(tester, animals, SaleNative(), restricted: true);
    final group = find.byKey(const ValueKey(AppWidgetKeys.bajaGroupFilter));
    await tester.ensureVisible(group);
    await tester.tap(group);
    await tester.pumpAndSettle();
    expect(find.text('Outside group'), findsNothing);
    await tester.tap(find.text('Actual physical group').last);
    await tester.pumpAndSettle();
    expect(find.text('#42 · Aves'), findsOneWidget);
    expect(find.text('#99 · Aves'), findsNothing);
    await tester.tap(group);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Todos').last);
    await tester.pumpAndSettle();
    expect(find.text('#99 · Aves'), findsNothing);
    expect(find.byType(InputChip), findsNothing);
    expect(animals.legacyWrites, 0);
  });

  for (final scope in [
    ('postura', true),
    ('ornamental', true),
    ('carne', false),
  ]) {
    testWidgets(
      'grouped ${scope.$1} income=${scope.$2} baja never queries native periods',
      (tester) async {
        final animals = SaleAnimals()..purposeCode = scope.$1;
        final native = SaleNative()
          ..periodFailure = const PostgrestException(
            message: 'Native lookup unavailable',
            code: '42501',
          );
        await pumpSale(tester, animals, native);
        await tester.tap(find.text(scope.$2 ? 'Ingreso autorizado' : 'Muerte'));
        await tester.ensureVisible(find.byType(CheckboxListTile));
        await tester.tap(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();
        await submitSale(tester);
        expect(animals.legacyWrites, 1);
        expect(native.reads, 0);
      },
    );
  }
  testWidgets(
    'enabled meat income lookup failure blocks instead of falling back',
    (tester) async {
      final animals = SaleAnimals();
      final native = SaleNative()
        ..periodFailure = const PostgrestException(
          message: 'Native lookup unavailable',
          code: '42501',
        );
      final access = SaleCycles([]);
      await pumpSale(tester, animals, native, economics: access);
      await chooseAnimal(tester);
      await submitSale(tester);
      expect(access.accessCalls, greaterThan(0));
      expect(native.reads, greaterThan(0));
      expect(animals.legacyWrites, 0);
    },
  );
  testWidgets(
    'confirmed remote-disabled meat economics preserves the authorized legacy baja',
    (tester) async {
      final animals = SaleAnimals();
      final native = SaleNative()
        ..periodFailure = const PostgrestException(
          message: 'Native lookup unavailable',
          code: '42501',
        );
      final access = SaleCycles([])..enabled = false;
      await pumpSale(tester, animals, native, economics: access);
      await chooseAnimal(tester);
      await submitSale(tester);
      expect(access.accessCalls, greaterThan(0));
      expect(native.reads, 0);
      expect(animals.legacyWrites, 1);
    },
  );
  testWidgets(
    'original Cycle sale keeps the old lifecycle writer for an authoritatively unbound selection',
    (tester) async {
      final native = SaleNative()..unbound = true;
      final legacy = SaleLegacy();
      await pumpSale(
        tester,
        SaleAnimals(),
        native,
        cycle: true,
        legacy: legacy,
        cycleMembers: [
          EconomicsV2CycleMember(
            animalId: saleAnimalId,
            label: 'Legacy member',
            joinedOn: DateTime(2026, 8),
            isActive: true,
          ),
        ],
      );
      await tester.tap(
        find.byKey(const ValueKey(AppWidgetKeys.financeCycleAnimalsSell)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      final next = find.byKey(
        const ValueKey(AppWidgetKeys.financeCycleAnimalsSaleContinue),
      );
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey(AppWidgetKeys.financeCycleAnimalsSaleAmount)),
        '12',
      );
      await tester.enterText(
        find.byKey(const ValueKey(AppWidgetKeys.financeCycleAnimalsSaleWeight)),
        '3',
      );
      await tester.tap(
        find.byKey(
          const ValueKey(AppWidgetKeys.financeCycleAnimalsSaleConfirm),
        ),
      );
      await tester.pumpAndSettle();
      expect(native.sales, isEmpty);
      expect(legacy.sales.single.cycleId, 'not-a-native-period');
      expect(legacy.sales.single.animalIds, [saleAnimalId]);
      expect(legacy.sales.single.totalAmount, 12);
    },
  );
  testWidgets(
    'the original Cycle sale button dispatches a captured selection to the native form',
    (tester) async {
      final native = SaleNative();
      await pumpSale(
        tester,
        SaleAnimals(),
        native,
        cycle: true,
        cycleMembers: [
          EconomicsV2CycleMember(
            animalId: saleAnimalId,
            label: 'Historical label',
            joinedOn: DateTime(2026, 8),
            isActive: true,
          ),
        ],
      );
      await tester.tap(
        find.byKey(const ValueKey(AppWidgetKeys.financeCycleAnimalsSell)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      final next = find.byKey(
        const ValueKey(AppWidgetKeys.financeCycleAnimalsSaleContinue),
      );
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.byType(RegistrarBajaSheet), findsOneWidget);
      await tester.tap(find.text('Ingreso autorizado'));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('baja-amount-field')), '10');
      await tester.enterText(
        find.byKey(const ValueKey(AppWidgetKeys.groupMeatSaleKg)),
        '2',
      );
      await submitSale(tester);
      expect(native.sales.single.periodId, openPeriodId);
      expect(native.sales.single.groupId, groupId);
      expect(native.sales.single.animalIds, [saleAnimalId]);
    },
  );
  testWidgets(
    'a physically sold animal is removed before a new sale intent can write',
    (tester) async {
      final animals = SaleAnimals();
      final native = SaleNative();
      await pumpSale(tester, animals, native);
      await chooseAnimal(tester);
      animals.active = false;
      await submitSale(tester);
      expect(native.sales, isEmpty);
      expect(animals.legacyWrites, 0);
      expect(find.textContaining('La selección cambió.'), findsOneWidget);
    },
  );
  for (final code in ['42501', '23514']) {
    testWidgets('native $code rejection never calls the legacy baja writer', (
      tester,
    ) async {
      final animals = SaleAnimals();
      final native = SaleNative()
        ..failure = PostgrestException(message: 'private_secret', code: code);
      await pumpSale(tester, animals, native);
      await chooseAnimal(tester);
      await tester.enterText(find.byKey(const Key('baja-amount-field')), '1');
      await tester.enterText(
        find.byKey(const ValueKey(AppWidgetKeys.groupMeatSaleKg)),
        '1',
      );
      await submitSale(tester);
      expect(native.sales, hasLength(1));
      expect(animals.legacyWrites, 0);
      expect(find.textContaining('private_secret'), findsNothing);
      expect(
        find.textContaining(
          code == '42501'
              ? 'No tienes acceso'
              : 'no está disponible para animales capturados',
        ),
        findsOneWidget,
      );
    });
  }
  testWidgets(
    'unbound income baja retains its legacy route without a fabricated kg',
    (tester) async {
      final animals = SaleAnimals();
      final native = SaleNative()..unbound = true;
      await pumpSale(tester, animals, native);
      await chooseAnimal(tester);
      expect(
        find.byKey(const ValueKey(AppWidgetKeys.groupMeatSaleKg)),
        findsNothing,
      );
      await submitSale(tester);
      expect(animals.legacyWrites, 1);
      expect(native.sales, isEmpty);
    },
  );
  testWidgets('duplicate taps cannot enqueue a second native operation', (
    tester,
  ) async {
    final native = SaleNative()..gate = Completer<void>();
    await pumpSale(tester, SaleAnimals(), native);
    await chooseAnimal(tester);
    await tester.enterText(find.byKey(const Key('baja-amount-field')), '0');
    await tester.enterText(
      find.byKey(const ValueKey(AppWidgetKeys.groupMeatSaleKg)),
      '2',
    );
    final button = find.widgetWithText(FilledButton, 'Registrar baja');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    expect(native.sales, hasLength(1));
    native.gate!.complete();
    await tester.pumpAndSettle();
    expect(native.sales, hasLength(1));
  });
  testWidgets(
    'editing a captured baja displays a localized refusal and keeps the editor open',
    (tester) async {
      final animals = SaleAnimals()..refuse = true;
      await pumpSale(tester, animals, SaleNative(), edit: true);
      final button = find.widgetWithText(FilledButton, 'Guardar cambios');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.textContaining('private_secret'), findsNothing);
      expect(
        find.textContaining('no está disponible para animales capturados'),
        findsOneWidget,
      );
      expect(find.byType(EditarBajaSheet), findsOneWidget);
      expect(animals.edits, 1);
    },
  );
  for (final cycle in [false, true]) {
    for (final timeout in [false, true]) {
      testWidgets(
        '${cycle ? 'Cycle' : 'General'} native sale keeps frozen IDs and exact payload after ${timeout ? 'timeout' : '503'} closing commit',
        (tester) async {
          final animals = SaleAnimals();
          final native = SaleNative()
            ..uncertain = true
            ..timeout = timeout;
          await pumpSale(tester, animals, native, cycle: cycle);
          if (cycle) {
            await tester.tap(
              find.byKey(const ValueKey(AppWidgetKeys.cyclePhysicalSale)),
            );
            await tester.pumpAndSettle();
          }
          final group = find.byKey(
            const ValueKey(AppWidgetKeys.bajaGroupFilter),
          );
          await tester.ensureVisible(group);
          await tester.tap(group);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Actual physical group').last);
          await tester.pumpAndSettle();
          expect(find.byType(InputChip), findsNothing);
          await chooseAnimal(tester);
          await tester.enterText(
            find.byKey(const Key('baja-amount-field')),
            '123.4500',
          );
          await tester.enterText(
            find.byKey(const Key('baja-notes-field')),
            '  caller notes  ',
          );
          await tester.enterText(
            find.byKey(const ValueKey(AppWidgetKeys.groupMeatSaleKg)),
            '4.1250',
          );
          await submitSale(tester);
          expect(native.sales, hasLength(1));
          expect(animals.legacyWrites, 0);
          final reads = native.reads;
          expect(
            tester.widget<DropdownButton<String?>>(group).onChanged,
            isNull,
          );
          final retry = find.widgetWithText(FilledButton, 'Reintentar envío');
          await tester.ensureVisible(retry);
          await tester.tap(retry);
          await tester.pumpAndSettle();
          expect(native.sales, hasLength(2));
          expect(identical(native.sales[0], native.sales[1]), isTrue);
          expect(native.reads, reads);
          expect(
            native.sales.last.params,
            containsPair('p_period_id', openPeriodId),
          );
          expect(
            native.sales.last.params,
            containsPair('p_saleable_kg', '4.1250'),
          );
          expect(
            native.sales.last.params,
            containsPair('p_total_amount', '123.4500'),
          );
          expect(
            native.sales.last.params,
            containsPair('p_notes', '  caller notes  '),
          );
          expect(native.sales.last.animalIds, [saleAnimalId]);
          expect(animals.legacyWrites, 0);
          if (cycle) expect(find.byType(RegistrarBajaSheet), findsNothing);
        },
      );
    }
  }
  testWidgets('General Baja asks for actual kg using the catalog income flag', (
    tester,
  ) async {
    final animals = SaleAnimals();
    await pumpSale(tester, animals, SaleNative());
    await chooseAnimal(tester);
    expect(find.text('Peso real de venta (kg)'), findsOneWidget);
    await submitSale(tester);
    expect(
      find.text('Indica el peso real positivo y el importe de la venta.'),
      findsOneWidget,
    );
    expect(animals.legacyWrites, 0);
  });

  testWidgets('captured non-sale refusal never leaks database details', (
    tester,
  ) async {
    final animals = SaleAnimals()..refuse = true;
    await pumpSale(tester, animals, SaleNative());
    await tester.tap(find.text('Muerte'));
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await submitSale(tester);
    expect(find.textContaining('private_secret'), findsNothing);
    expect(
      find.textContaining('no está disponible para animales capturados'),
      findsOneWidget,
    );
    expect(animals.legacyWrites, 1);
  });

  testWidgets(
    'Cycle sale opens fresh physical inventory, not historical member IDs',
    (tester) async {
      final animals = SaleAnimals();
      await pumpSale(tester, animals, SaleNative(), cycle: true);
      await tester.tap(
        find.byKey(const ValueKey(AppWidgetKeys.cyclePhysicalSale)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RegistrarBajaSheet), findsOneWidget);
      expect(find.text('#42 · Aves'), findsOneWidget);
      expect(find.textContaining('Historical sold member'), findsNothing);
    },
  );
}

Future<void> pumpSale(
  WidgetTester tester,
  SaleAnimals animals,
  SaleNative native, {
  bool cycle = false,
  bool edit = false,
  bool restricted = false,
  List<EconomicsV2CycleMember> cycleMembers = const [],
  SaleLegacy? legacy,
  SaleCycles? economics,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1000, 1600);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final container = ProviderContainer.test(
    overrides: [
      animalesRepositoryProvider.overrideWithValue(animals),
      groupMeatRepositoryProvider.overrideWithValue(native),
      economicsV2RepositoryProvider.overrideWithValue(
        economics ?? SaleCycles(cycleMembers),
      ),
      economicsV2LifecycleRepositoryProvider.overrideWithValue(
        legacy ?? SaleLegacy(),
      ),
    ],
  );
  if (cycle) {
    final mutations = financeCycleWorkspaceMutationsProvider(
      groupFarmId,
      'not-a-native-period',
    );
    container.listen(mutations, (_, _) {});
    await container.read(mutations.future);
    final workflow = container.read(
      financeCyclesWorkflowProvider(groupFarmId).notifier,
    );
    workflow.openCycle('not-a-native-period');
    workflow.showCycleView(FinanceCyclesView.animals);
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: edit
              ? EditarBajaSheet(
                  baja: BajaAnimal(
                    id: groupSnapshotId,
                    granjaId: groupFarmId,
                    tipoAnimalId: 'type',
                    razonBajaId: groupSnapshotId,
                    fechaBaja: DateTime(2026, 12, 8),
                    cantidadAnimales: 1,
                    tipoNombre: 'Aves',
                    razonNombre: 'Ingreso autorizado',
                    brazaletes: const [42],
                  ),
                  isDark: false,
                )
              : cycle
              ? SingleChildScrollView(
                  child: FinanceCycleAnimalsSection(
                    farmId: groupFarmId,
                    cycleId: 'not-a-native-period',
                    detail: saleCycleDetail,
                    members: EconomicsV2CycleMembers(
                      members: cycleMembers,
                      candidates: const [],
                    ),
                    canAssign: true,
                    isPending: false,
                    now: () => DateTime(2026, 12, 8),
                  ),
                )
              : RegistrarBajaSheet(
                  granjaId: groupFarmId,
                  isDark: false,
                  tipoAnimalIdInicial: 'type',
                  nativePeriods: restricted ? groupPage().items : null,
                  requireNativePeriod: restricted,
                ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> chooseAnimal(WidgetTester tester) async {
  await tester.tap(find.text('Ingreso autorizado'));
  await tester.ensureVisible(find.byType(CheckboxListTile));
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pumpAndSettle();
}

Future<void> submitSale(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Registrar baja');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

class SaleAnimals extends Fake implements AnimalesRepository {
  int legacyWrites = 0;
  int edits = 0;
  bool refuse = false;
  bool active = true;
  List<Animal> extraAnimals = [];
  String purposeCode = 'carne';
  @override
  Future<void> actualizarBaja({
    required String id,
    required String razonBajaId,
    required DateTime fechaBaja,
    double? importeTotal,
    String? notas,
  }) async {
    edits++;
    if (refuse) {
      throw const PostgrestException(
        message: 'private_secret SQL internal',
        code: '23514',
      );
    }
  }

  @override
  Future<List<TipoAnimal>> getTipos(String farm) async => const [
    TipoAnimal(
      id: 'type',
      granjaId: groupFarmId,
      nombre: 'Aves',
      createdBy: 'user',
    ),
  ];
  @override
  Future<List<CatalogoItem>> getRazonesBaja(String farm) async => [
    CatalogoItem.fromJson({
      'id': groupSnapshotId,
      'nombre': 'Ingreso autorizado',
      'genera_ingreso': true,
    }),
    CatalogoItem.fromJson({
      'id': 'death',
      'nombre': 'Muerte',
      'genera_ingreso': false,
    }),
  ];
  @override
  Future<List<CatalogoItem>> getPropositos(String farm) async => [
    CatalogoItem(
      id: salePurposeId,
      nombre: 'Carne real',
      calculationCode: purposeCode,
    ),
  ];
  @override
  Future<List<Animal>> getAnimales(String farm) async =>
      active ? [saleAnimal, ...extraAnimals] : [];
  @override
  Future<void> registrarBajaAnimales(RegistrarBajaAnimalesInput input) async {
    legacyWrites++;
    if (refuse) {
      throw const PostgrestException(
        message: 'private_secret SQL internal',
        code: '23514',
      );
    }
  }
}

class SaleNative extends Fake implements GroupMeatRepository {
  int reads = 0;
  bool unbound = false;
  Completer<void>? gate;
  bool uncertain = false;
  bool timeout = false;
  bool committed = false;
  Object? failure;
  Object? periodFailure;
  final sales = <GroupMeatSale>[];
  @override
  Future<List<GroupEconomicsPeriod>> periods(String farm) async {
    reads++;
    if (periodFailure case final error?) throw error;
    return unbound
        ? []
        : committed
        ? groupPage(closed: true).items
        : groupPage().items;
  }

  @override
  Future<GroupMeatSaleReceipt> sell(GroupMeatSale request) async {
    sales.add(request);
    if (failure case final error?) throw error;
    if (gate case final pending?) await pending.future;
    if (uncertain && sales.length == 1) {
      committed = true;
      if (timeout) throw TimeoutException('private lost closing receipt');
      throw const PostgrestException(
        message: 'private lost receipt',
        code: '503',
      );
    }
    committed = true;
    return GroupMeatSaleReceipt.decode(
      saleReceiptJson(request, closed: true),
      request,
    );
  }
}

class SaleCycles extends Fake implements EconomicsV2Repository {
  SaleCycles(this.members);
  final List<EconomicsV2CycleMember> members;
  bool enabled = true;
  int accessCalls = 0;
  @override
  Future<EconomicsV2FarmAccess> getAccess(String farmId) async {
    accessCalls++;
    return EconomicsV2FarmAccess(
      farmId: farmId,
      enabled: enabled,
      role: 'editor',
      canEdit: true,
    );
  }

  @override
  Future<EconomicsV2CycleDetail> getCycleDetail({
    required String farmId,
    required String cycleId,
  }) async => saleCycleDetail;
  @override
  Future<List<EconomicsV2CycleSummary>> getCycleSummaries(
    String farmId,
  ) async => [];
  @override
  Future<EconomicsV2CycleMembers> getCycleMembers({
    required String farmId,
    required String cycleId,
  }) async => EconomicsV2CycleMembers(members: members, candidates: []);
}

class SaleLegacy extends Fake implements EconomicsV2LifecycleRepository {
  final sales = <EconomicsV2CycleSaleRequest>[];
  @override
  Future<EconomicsV2CycleSaleRecorded> recordCycleAnimalSale(
    EconomicsV2CycleSaleRequest request,
  ) async {
    sales.add(request);
    return EconomicsV2CycleSaleRecorded(
      saleId: groupSnapshotId,
      cycleId: request.cycleId,
      soldCount: request.animalIds.length,
      status: EconomicsV2CycleStatus.open,
    );
  }
}

Map<String, Object?> saleReceiptJson(
  GroupMeatSale request, {
  bool closed = false,
}) => {
  'contract_version': 'group-economics.forward.v3',
  'receipt_version': request.animalIds.length > 1
      ? (closed
            ? 'group-meat-sale-batch-closing.v1'
            : 'group-meat-sale-batch.v1')
      : (closed
            ? 'group-meat-sale-individual-closing.v1'
            : 'group-meat-sale-individual.v1'),
  'operation_id': request.operationId,
  'period_id': request.periodId,
  'group_id': request.groupId,
  'sale_id': closedPeriodId,
  'baja_id': groupSnapshotId,
  'sold_on': request.params['p_sold_on'],
  'quantity': request.animalIds.length,
  'record_kind': request.animalIds.length > 1 ? 'group' : 'individual',
  'source_status': closed ? 'closed' : 'open',
  'snapshot_id': closed ? groupSnapshotId : null,
  'source_digest': 'validated-server-digest',
  'event_position': 5,
  'replayed': true,
  if (request.animalIds.length > 1) ...{
    'animal_ids': request.animalIds,
    'dispositions': [
      for (final id in request.animalIds) {'animal_id': id},
    ],
  } else ...{
    'animal_id': request.animalIds.single,
    'disposition': {'animal_id': request.animalIds.single},
  },
};

final saleAnimal = Animal(
  id: saleAnimalId,
  granjaId: groupFarmId,
  tipoAnimalId: 'type',
  grupoId: groupId,
  propositoId: salePurposeId,
  brazalete: 42,
  fechaAdquisicion: DateTime(2026, 9),
  activo: true,
  tipoNombre: 'Aves',
  grupoNombre: 'Actual physical group',
);
final saleCycleDetail = EconomicsV2CycleDetail(
  cycleId: 'not-a-native-period',
  farmId: groupFarmId,
  name: 'Historical cycle',
  status: EconomicsV2CycleStatus.open,
  startsOn: DateTime(2026, 8),
  purposeId: salePurposeId,
  purposeName: 'Carne',
  purpose: EconomicsV2Purpose.carne,
  activeAnimalCount: 0,
  exitedAnimalCount: 1,
  feedCost: 0,
  directExpenseTotal: 0,
  revenue: 50,
  totalCost: 0,
  profit: 50,
  updatedAt: DateTime(2026, 9),
);
