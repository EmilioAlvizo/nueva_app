// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rancho/features/animales/group_meat_admission.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../finanzas/fixtures/group_economics_fixtures.dart';

void main() {
  test(
    'inhabited uncaptured group requires explicit baseline without a fallback',
    () async {
      var calls = 0;
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only-key',
        httpClient: MockClient((request) async {
          calls++;
          return http.Response(
            jsonEncode({
              'code': '23514',
              'message': 'Invalid Group writer request',
              'details': jsonEncode({
                'contract_version': 'group-economics.forward.v3',
                'code': 'baseline_required',
                'field': 'group_id',
                'entity_id': groupId,
              }),
            }),
            400,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      await expectLater(
        SupabaseGroupMeatRepository(client).admit(_request(total: '100')),
        throwsA(isA<GroupMeatBaselineRequired>()),
      );
      expect(calls, 1);
    },
  );
  test(
    'total-only admission sends one atomic RPC with stable child IDs across uncertain retry',
    () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          if (requests.length == 1) {
            throw const FormatException('Uncertain transport result');
          }
          final params = jsonDecode(request.body) as Map;
          return http.Response(
            jsonEncode({
              'contract_version': 'group-economics.forward.v3',
              'receipt_version': 'group-meat-admission.v1',
              'operation_id': params['p_operation_id'],
              'alta_id': groupSnapshotId,
              'period_id': openPeriodId,
              'animal_ids': (params['p_animales'] as List)
                  .map((row) => row['animal_id'])
                  .toList(),
              'effective_on': '2026-12-04',
              'acquisition_cost': 100,
              'replayed': true,
            }),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      final request = GroupMeatAdmission.create(
        farmId: groupFarmId,
        groupId: groupId,
        typeId: groupSnapshotId,
        purposeId: closedPeriodId,
        acquisitionTypeId: openPeriodId,
        acquiredOn: DateTime(2026, 9, 1),
        quantity: 3,
        totalCost: '100',
      );
      final repository = SupabaseGroupMeatRepository(client);
      await expectLater(repository.admit(request), throwsFormatException);
      final receipt = await repository.admit(request);
      expect(requests, hasLength(2));
      expect(requests[0].body, requests[1].body);
      expect(
        requests.last.url.path,
        '/rest/v1/rpc/registrar_alta_grupo_carne_v1',
      );
      final params = jsonDecode(requests.last.body) as Map;
      expect(
        params.keys,
        unorderedEquals([
          'p_granja_id',
          'p_operation_id',
          'p_grupo_id',
          'p_tipo_animal_id',
          'p_tipo_adquisicion_id',
          'p_fecha_adquisicion',
          'p_animales',
          'p_costo_total',
          'p_proveedor',
          'p_notas',
        ]),
      );
      final animals = params['p_animales'] as List;
      expect(animals, hasLength(3));
      expect(animals.map((row) => row['animal_id']).toSet(), hasLength(3));
      expect(
        animals.every((row) => !row.containsKey('costo_adquisicion')),
        isTrue,
      );
      expect(params['p_costo_total'], '100');
      expect(receipt.periodId, openPeriodId);
      expect(receipt.effectiveOn, DateTime(2026, 12, 4));
      expect(receipt.replayed, isTrue);
    },
  );

  test(
    'explicit individual costs remain different and exact, not equal-split',
    () {
      final request = _request(
        costs: ['200.000000000000000001', '300', '400'],
        total: '900.000000000000000001',
      );
      final rows = request.toRpcParams()['p_animales'] as List;
      expect(rows.map((row) => row['costo_adquisicion']), [
        '200.000000000000000001',
        '300',
        '400',
      ]);
    },
  );

  for (final entry in <String, ({List<String?>? costs, String? total})>{
    'unknown cost is not zero': (costs: null, total: null),
    'partial individual costs reject even with total': (
      costs: ['200', null, '400'],
      total: '900',
    ),
    'fractional-cent total is not silently rounded': (
      costs: null,
      total: '100.001',
    ),
    'individual total must match exactly': (
      costs: ['200', '300', '400'],
      total: '899.999999999999999999',
    ),
    'negative cost': (costs: ['-1', '0', '0'], total: null),
  }.entries) {
    test(
      entry.key,
      () => expect(
        () => _request(costs: entry.value.costs, total: entry.value.total),
        throwsArgumentError,
      ),
    );
  }

  test('explicit zero cost is valid', () {
    expect(_request(total: '0').toRpcParams()['p_costo_total'], '0');
  });

  test(
    'permission error never falls back to legacy or performs partial child writes',
    () async {
      final calls = <String>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only-key',
        httpClient: MockClient((request) async {
          calls.add(request.url.path);
          return http.Response(
            jsonEncode({'code': '42501', 'message': 'Forbidden'}),
            403,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      await expectLater(
        SupabaseGroupMeatRepository(client).admit(_request(total: '100')),
        throwsA(isA<PostgrestException>()),
      );
      expect(calls, ['/rest/v1/rpc/registrar_alta_grupo_carne_v1']);
    },
  );
}

GroupMeatAdmission _request({List<String?>? costs, String? total}) =>
    GroupMeatAdmission.create(
      farmId: groupFarmId,
      groupId: groupId,
      typeId: groupSnapshotId,
      purposeId: closedPeriodId,
      acquisitionTypeId: openPeriodId,
      acquiredOn: DateTime(2026, 9, 1),
      quantity: 3,
      individualCosts: costs,
      totalCost: total,
    );
