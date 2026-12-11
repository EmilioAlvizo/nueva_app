import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/core/testing/app_widget_keys.dart';
import 'package:rancho/l10n/app_localizations.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/animales/animales_repository.dart'
    show AnimalesRepository;
import 'package:rancho/features/animales/registrar_baja_sheet.dart';
import 'package:rancho/features/model/animal/animal.dart';
import 'package:rancho/features/model/bajaAnimal/registrar_baja_animales_input.dart';
import 'package:rancho/features/model/catalogoItem/catalogo_item.dart';
import 'package:rancho/features/model/tipoAnimal/tipoAnimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('group filter intersects search and preserves selection', (
    tester,
  ) async {
    await _pumpSheet(tester);
    final group = find.byKey(const ValueKey(AppWidgetKeys.bajaGroupFilter));
    expect(group, findsOneWidget);
    await tester.ensureVisible(group);
    await tester.tap(group);
    await tester.pumpAndSettle();
    expect(find.text('Ponedoras').last, findsOneWidget);
    await tester.tap(find.text('Ponedoras').last);
    await tester.pumpAndSettle();
    expect(find.text('#22 · Gallinas'), findsOneWidget);
    expect(find.text('#24 · Gallinas'), findsNothing);
    expect(find.text('#25 · Gallinas'), findsNothing);
    expect(
      tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .every((tile) => tile.value == false),
      isTrue,
    );
    final selected = find.widgetWithText(CheckboxListTile, '#22 · Gallinas');
    await tester.ensureVisible(selected);
    await tester.tap(selected);
    await tester.pumpAndSettle();
    await tester.ensureVisible(group);
    await tester.tap(group);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recría').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, '#22 · Ponedoras'), findsOneWidget);
    expect(find.text('1 animal seleccionado'), findsOneWidget);
    expect(find.text('#24 · Gallinas'), findsOneWidget);
    final search = find.byKey(const Key('baja-search-field'));
    await tester.ensureVisible(search);
    await tester.enterText(search, '22');
    await tester.pump();
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.widgetWithText(InputChip, '#22 · Ponedoras'), findsOneWidget);
    await tester.enterText(search, '');
    await tester.ensureVisible(group);
    await tester.tap(group);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Todos').last);
    await tester.pumpAndSettle();
    expect(find.text('#25 · Gallinas'), findsOneWidget);
    expect(find.widgetWithText(InputChip, '#22 · Ponedoras'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('type change resets group and clears selection', (tester) async {
    await _pumpSheet(tester);
    final group = find.byKey(const ValueKey(AppWidgetKeys.bajaGroupFilter));
    expect(group, findsOneWidget);
    await tester.ensureVisible(group);
    await tester.tap(group);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ponedoras').last);
    await tester.pumpAndSettle();
    final selected = find.widgetWithText(CheckboxListTile, '#22 · Gallinas');
    await tester.ensureVisible(selected);
    await tester.tap(selected);
    await tester.pumpAndSettle();
    final type = find.byKey(const Key('baja-animal-type-dropdown'));
    await tester.ensureVisible(type);
    await tester.tap(type);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borregos').last);
    await tester.pumpAndSettle();
    expect(find.text('#26 · Borregos'), findsOneWidget);
    expect(find.byType(InputChip), findsNothing);
    expect(find.text('No hay animales seleccionados'), findsOneWidget);
    await tester.ensureVisible(group);
    await tester.tap(group);
    await tester.pumpAndSettle();
    expect(find.text('Ponedoras'), findsNothing);
    await tester.tap(find.text('Todos').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact controls and type popup preserve accessible geometry', (
    tester,
  ) async {
    await _pumpSheet(tester);
    final field = find.byKey(const Key('baja-animal-type-field'));
    final width = tester.getSize(field).width;

    await tester.tap(find.byKey(const Key('baja-animal-type-dropdown')));
    await tester.pumpAndSettle();
    final option = find.byKey(const Key('baja-animal-type-option-type-1'));
    final menu = find
        .ancestor(of: option, matching: find.byType(Material))
        .first;
    expect(tester.getSize(menu).width, closeTo(width, 1));
    expect(tester.getSize(option).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Gallinas').last);
    await tester.pumpAndSettle();

    final dateHeight = _decoratorHeight(tester, const Key('baja-date-field'));
    final amountHeight = tester
        .getSize(find.byKey(const Key('baja-amount-field')))
        .height;
    final searchHeight = tester
        .getSize(find.byKey(const Key('baja-search-field')))
        .height;
    expect((dateHeight - amountHeight).abs(), lessThanOrEqualTo(2));
    expect((searchHeight - amountHeight).abs(), lessThanOrEqualTo(2));
  });

  testWidgets('required reason and animal validation remain sequential', (
    tester,
  ) async {
    await _pumpSheet(tester);
    final submit = find.widgetWithText(FilledButton, 'Registrar baja');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Selecciona una razón de baja.'), findsOneWidget);

    await tester.ensureVisible(find.text('Muerte'));
    await tester.tap(find.text('Muerte'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Selecciona al menos un animal.'), findsOneWidget);
  });

  testWidgets('search cannot expose a temporally ineligible animal', (
    tester,
  ) async {
    await _pumpSheet(tester);
    await tester.ensureVisible(find.byKey(const Key('baja-search-field')));
    await tester.enterText(find.byKey(const Key('baja-search-field')), '13');
    await tester.pump();

    expect(find.text('#13 · Gallinas'), findsNothing);
    expect(
      find.text('No hay animales que coincidan con la búsqueda.'),
      findsOneWidget,
    );
  });

  for (final isDark in [false, true]) {
    testWidgets(
      '${isDark ? 'dark' : 'light'} draggable shell stays usable with keyboard',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(700, 500);
        tester.view.viewInsets = const FakeViewPadding(bottom: 180);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetViewInsets);

        await _pumpSheet(tester, isDark: isDark, configureView: false);
        expect(
          tester.getSize(find.byKey(const Key('registrar-baja-sheet'))).height,
          lessThanOrEqualTo((500 - 180) * 0.96 + 1),
        );
        expect(
          find.byKey(const Key('registrar-baja-scroll-view')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

double _decoratorHeight(WidgetTester tester, Key parentKey) => tester
    .getSize(
      find.descendant(
        of: find.byKey(parentKey),
        matching: find.byType(InputDecorator),
      ),
    )
    .height;

Future<void> _pumpSheet(
  WidgetTester tester, {
  bool isDark = false,
  bool configureView = true,
}) async {
  if (configureView) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }
  final repository = _FakeAnimalesRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [animalesRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: isDark ? ThemeData.dark(useMaterial3: true) : null,
        home: Scaffold(
          body: RegistrarBajaSheet(
            granjaId: 'farm-1',
            isDark: isDark,
            tipoAnimalIdInicial: 'type-1',
            initialBajaDate: DateTime(2024, 1, 23),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeAnimalesRepository extends AnimalesRepository {
  _FakeAnimalesRepository() : super(_buildClient());

  @override
  Future<List<TipoAnimal>> getTipos(String granjaId) async => const [
    TipoAnimal(
      id: 'type-2',
      granjaId: 'farm-1',
      nombre: 'Borregos',
      createdBy: 'user-1',
    ),
    TipoAnimal(
      id: 'type-1',
      granjaId: 'farm-1',
      nombre: 'Gallinas',
      createdBy: 'user-1',
    ),
  ];

  @override
  Future<List<CatalogoItem>> getRazonesBaja(String granjaId) async => const [
    CatalogoItem(id: 'reason-1', nombre: 'Muerte'),
  ];

  @override
  Future<List<Animal>> getAnimales(String granjaId) async => [
    _animal(id: 'eligible', bracelet: 22, date: DateTime(2024, 1, 22)),
    _animal(id: 'future', bracelet: 13, date: DateTime(2025, 1, 13)),
    _animal(id: 'same-group', bracelet: 23, date: DateTime(2024, 1, 22)),
    _animal(
      id: 'other-group',
      bracelet: 24,
      date: DateTime(2024, 1, 22),
      groupId: 'group-2',
      groupName: 'Recría',
    ),
    _animal(
      id: 'ungrouped',
      bracelet: 25,
      date: DateTime(2024, 1, 22),
      groupId: null,
      groupName: 'Sin grupo',
    ),
    _animal(
      id: 'other-type',
      bracelet: 26,
      date: DateTime(2024, 1, 22),
      groupId: 'group-3',
      groupName: 'Rebaño',
      typeId: 'type-2',
      typeName: 'Borregos',
    ),
  ];

  @override
  Future<void> registrarBajaAnimales(RegistrarBajaAnimalesInput input) async {}
}

Animal _animal({
  required String id,
  required int bracelet,
  required DateTime date,
  String? groupId = 'group-1',
  String groupName = 'Ponedoras',
  String typeId = 'type-1',
  String typeName = 'Gallinas',
}) => Animal(
  id: id,
  granjaId: 'farm-1',
  tipoAnimalId: typeId,
  grupoId: groupId,
  brazalete: bracelet,
  fechaAdquisicion: date,
  activo: true,
  tipoNombre: typeName,
  grupoNombre: groupName,
);

SupabaseClient _buildClient() {
  final client = SupabaseClient('https://example.supabase.co', 'anon-key');
  client.auth.stopAutoRefresh();
  return client;
}
