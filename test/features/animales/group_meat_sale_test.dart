// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rancho/features/animales/animales_repository.dart'
    show AnimalesRepository;
import 'package:rancho/features/animales/animal_mutation_error.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:rancho/features/animales/group_meat_sale.dart';
import 'package:rancho/features/model/animal/animal.dart';
import 'package:rancho/l10n/app_localizations_es.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../finanzas/fixtures/group_economics_fixtures.dart';
import 'native_group_sale_ui_test.dart' show saleAnimal, saleReceiptJson;

GroupMeatSale request({
  int count = 1,
  String kg = '1.2500',
  String amount = '0.00',
}) => GroupMeatSale(
  period: groupPage().items.single,
  animals: [
    saleAnimal,
    if (count > 1)
      Animal(
        id: groupSnapshotId,
        granjaId: groupFarmId,
        tipoAnimalId: saleAnimal.tipoAnimalId,
        grupoId: groupId,
        propositoId: saleAnimal.propositoId,
        fechaAdquisicion: saleAnimal.fechaAdquisicion,
        activo: true,
        tipoNombre: 'Aves',
        grupoNombre: 'Physical',
      ),
  ],
  soldOn: DateTime.utc(2026, 12, 8),
  kg: kg,
  amount: amount,
  reasonId: groupSnapshotId,
  notes: '  exact notes  ',
);

void main() {
  test(
    'reason catalog reads the real income flag, preserving nullable compatibility',
    () async {
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only',
        httpClient: MockClient((r) async {
          expect(r.url.queryParameters['select'], contains('genera_ingreso'));
          return http.Response(
            jsonEncode([
              {
                'id': groupSnapshotId,
                'nombre': 'Not named Venta',
                'genera_ingreso': true,
              },
            ]),
            200,
            request: r,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      expect(
        (await AnimalesRepository(
          client,
        ).getRazonesBaja(groupFarmId)).single.generatesIncome,
        isTrue,
      );
    },
  );
  for (final count in [1, 2]) {
    for (final closed in [false, true]) {
      test(
        'decodes actual ${count == 1 ? 'individual' : 'batch'} ${closed ? 'closing' : 'partial'} receipt',
        () {
          final input = request(count: count);
          final receipt = GroupMeatSaleReceipt.decode(
            saleReceiptJson(input, closed: closed),
            input,
          );
          expect(receipt.sourceStatus, closed ? 'closed' : 'open');
          expect(receipt.snapshotId, closed ? groupSnapshotId : null);
          expect(receipt.periodId, openPeriodId);
        },
      );
    }
  }
  test('rejects a receipt containing duplicate animal dispositions', () {
    final input = request(count: 2);
    final json = saleReceiptJson(input)
      ..['dispositions'] = [
        {'animal_id': input.animalIds.first},
        {'animal_id': input.animalIds.first},
      ];
    expect(
      () => GroupMeatSaleReceipt.decode(json, input),
      throwsFormatException,
    );
  });
  for (final field in ['operation_id', 'period_id', 'group_id', 'animal_id']) {
    test('rejects receipt with different $field without a legacy fallback', () {
      final input = request();
      final json = saleReceiptJson(input)..[field] = otherGroupFarmId;
      expect(
        () => GroupMeatSaleReceipt.decode(json, input),
        throwsFormatException,
      );
    });
  }
  for (final kg in ['0', '-1', 'NaN', 'Infinity', '']) {
    test(
      'rejects actual kg $kg before any write',
      () => expect(() => request(kg: kg), throwsArgumentError),
    );
  }
  test(
    'preserves exact caller decimals, date, notes, operation and nine RPC arguments',
    () async {
      final calls = <http.Request>[];
      final input = request(amount: '123.4500');
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only',
        httpClient: MockClient((r) async {
          calls.add(r);
          return http.Response(
            jsonEncode(
              calls.length == 1
                  ? {'code': '503', 'message': 'private uncertain'}
                  : saleReceiptJson(input),
            ),
            calls.length == 1 ? 503 : 200,
            headers: {'content-type': 'application/json'},
            request: r,
            reasonPhrase: 'Service Unavailable',
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      final repository = SupabaseGroupMeatRepository(client);
      await expectLater(
        repository.sell(input),
        throwsA(isA<PostgrestException>()),
      );
      await repository.sell(input);
      expect(
        calls.map((r) => r.url.path),
        everyElement('/rest/v1/rpc/registrar_venta_grupo_carne_v1'),
      );
      expect(calls.first.body, calls.last.body);
      final params = jsonDecode(calls.last.body) as Map;
      expect(
        params.keys,
        unorderedEquals([
          'p_granja_id',
          'p_operation_id',
          'p_period_id',
          'p_animal_ids',
          'p_sold_on',
          'p_saleable_kg',
          'p_total_amount',
          'p_razon_baja_id',
          'p_notes',
        ]),
      );
      expect(params['p_saleable_kg'], '1.2500');
      expect(params['p_total_amount'], '123.4500');
      expect(params['p_sold_on'], '2026-12-08');
      expect(params['p_notes'], '  exact notes  ');
    },
  );
  test(
    'rejects mixed native and unbound animals without allocating revenue',
    () {
      final other = Animal(
        id: otherGroupFarmId,
        granjaId: groupFarmId,
        tipoAnimalId: 'type',
        fechaAdquisicion: DateTime(2026),
        activo: true,
        tipoNombre: 'Aves',
        grupoNombre: 'Unbound',
      );
      expect(
        () => nativeSalePeriod(groupFarmId, [
          saleAnimal,
          other,
        ], groupPage().items),
        throwsArgumentError,
      );
      expect(
        () =>
            nativeSalePeriod(otherGroupFarmId, [saleAnimal], groupPage().items),
        throwsArgumentError,
      );
      expect(nativeSalePeriod(groupFarmId, [other], groupPage().items), isNull);
    },
  );
  test(
    'failed captured reactivation never sends DELETE; legacy two-step remains separate',
    () async {
      final calls = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only',
        httpClient: MockClient((r) async {
          calls.add(r);
          return http.Response(
            jsonEncode({
              'code': '23514',
              'message': 'private_secret',
              'details': '{"private":"ledger"}',
            }),
            400,
            headers: {'content-type': 'application/json'},
            request: r,
            reasonPhrase: 'Bad Request',
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      await expectLater(
        AnimalesRepository(client).eliminarBaja(groupSnapshotId),
        throwsA(isA<PostgrestException>()),
      );
      expect(calls, hasLength(1));
      expect(calls.single.method, 'PATCH');
      expect(calls.single.url.path, '/rest/v1/animales');
    },
  );
  test(
    'safe errors distinguish access, invalid scalars, closed periods and baseline action',
    () {
      final l10n = AppLocalizationsEs();
      expect(
        animalMutationError(
          const PostgrestException(message: 'private_secret', code: '42501'),
          l10n,
        ),
        l10n.animalMutationAccessDenied,
      );
      expect(
        animalMutationError(
          const PostgrestException(message: 'private_secret', code: '22023'),
          l10n,
        ),
        l10n.animalMutationInvalid,
      );
      for (final code in ['baseline_required', 'closed_period_immutable']) {
        final error = PostgrestException(
          message: 'private_secret',
          code: '23514',
          details: jsonEncode({
            'contract_version': 'group-economics.forward.v3',
            'code': code,
          }),
        );
        expect(
          animalMutationError(error, l10n),
          code == 'baseline_required'
              ? l10n.groupMeatBaselineRequired
              : l10n.animalMutationClosed,
        );
      }
    },
  );
  test(
    'successful unbound baja deletion retains the existing two-request flow',
    () async {
      final calls = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only',
        httpClient: MockClient((r) async {
          calls.add(r);
          return http.Response('', 204, request: r);
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      await AnimalesRepository(client).eliminarBaja(groupSnapshotId);
      expect(calls.map((r) => r.method), ['PATCH', 'DELETE']);
    },
  );
  for (final active in [false, true]) {
    test(
      'captured ${active ? 'reactivation or move' : 'edit'} guard propagates once and is sanitized at presentation',
      () async {
        final calls = <http.Request>[];
        final client = SupabaseClient(
          'https://example.invalid',
          'test-only',
          httpClient: MockClient((r) async {
            calls.add(r);
            return http.Response(
              jsonEncode({
                'code': '23514',
                'message': 'private_secret',
                'details': 'internal ledger',
              }),
              400,
              request: r,
              headers: {'content-type': 'application/json'},
              reasonPhrase: 'Bad Request',
            );
          }),
        );
        client.auth.stopAutoRefresh();
        addTearDown(client.dispose);
        try {
          await AnimalesRepository(client).updateEjemplar(
            id: saleAnimal.id,
            tipoAnimalId: saleAnimal.tipoAnimalId,
            grupoId: active ? otherGroupFarmId : groupId,
            brazalete: 42,
            propositoId: active ? groupSnapshotId : saleAnimal.propositoId!,
            tipoAdquisicionId: groupSnapshotId,
            fechaAdquisicion: saleAnimal.fechaAdquisicion,
            costoAdquisicion: 10,
            activo: active,
          );
          fail('The server guard must propagate');
        } on PostgrestException catch (error) {
          expect(
            animalMutationError(error, AppLocalizationsEs()),
            isNot(contains('private_secret')),
          );
        }
        expect(calls, hasLength(1));
        expect(calls.single.method, 'PATCH');
      },
    );
  }
}
