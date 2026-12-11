// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rancho/features/animales/group_meat_baseline.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../finanzas/fixtures/group_economics_fixtures.dart';

void main() {
  test(
    'explicit activation uses four named parameters and the server instant',
    () async {
      final calls = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only-key',
        httpClient: MockClient((request) async {
          calls.add(request);
          final params = jsonDecode(request.body) as Map;
          return http.Response(
            jsonEncode({
              'contract_version': 'group-economics.forward.v3',
              'receipt_version': 'group-meat-baseline.v1',
              'operation_id': params['p_operation_id'],
              'period_id': openPeriodId,
              'animal_ids': [openPeriodId],
              'effective_on': '2026-12-04',
              'effective_at': '2026-12-04T23:59:59.123456Z',
              'acquisition_cost': 200,
              'replayed': calls.length > 1,
            }),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      final baseline = GroupMeatBaseline.create(
        farmId: groupFarmId,
        groupId: groupId,
        purposeId: closedPeriodId,
        animals: const [
          GroupMeatBaselineAnimal(
            id: openPeriodId,
            farmId: groupFarmId,
            groupId: groupId,
            purposeId: closedPeriodId,
            bracelet: 7,
            knownCost: '200.000000000000000001',
          ),
        ],
        missingCosts: const {},
      );
      final repository = SupabaseGroupMeatRepository(client);
      final first = await repository.activateBaseline(baseline);
      final replay = await repository.activateBaseline(baseline);
      expect(calls, hasLength(2));
      expect(calls.first.url.path, '/rest/v1/rpc/activar_base_grupo_carne_v1');
      expect(calls.first.body, calls.last.body);
      expect(
        (jsonDecode(calls.first.body) as Map).keys,
        unorderedEquals([
          'p_granja_id',
          'p_operation_id',
          'p_grupo_id',
          'p_costos',
        ]),
      );
      expect(first.effectiveAt, DateTime.parse('2026-12-04T23:59:59.123456Z'));
      expect(first.periodId, openPeriodId);
      expect(replay.replayed, isTrue);
    },
  );
  test(
    'baseline reads only public active scope and preserves numeric text',
    () async {
      final calls = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only-key',
        httpClient: MockClient((request) async {
          calls.add(request);
          if (calls.length == 2) {
            return http.Response(
              '[]',
              200,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }
          return http.Response(
            jsonEncode([
              {
                'id': openPeriodId,
                'granja_id': groupFarmId,
                'grupo_id': groupId,
                'proposito_id': closedPeriodId,
                'brazalete': 7,
                'costo_adquisicion': '200.123456789012345678901',
              },
              {
                'id': groupSnapshotId,
                'granja_id': groupFarmId,
                'grupo_id': groupId,
                'proposito_id': closedPeriodId,
                'brazalete': null,
                'costo_adquisicion': null,
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      final animals = await SupabaseGroupMeatRepository(client).baselineAnimals(
        farmId: groupFarmId,
        groupId: groupId,
        purposeId: closedPeriodId,
      );
      expect(calls, hasLength(2));
      expect(calls.first.method, 'GET');
      expect(calls.first.url.path, '/rest/v1/animales');
      expect(
        calls.first.url.queryParameters['select'],
        contains('costo_adquisicion::text'),
      );
      expect(calls.first.url.queryParameters['granja_id'], 'eq.$groupFarmId');
      expect(calls.first.url.queryParameters['grupo_id'], 'eq.$groupId');
      expect(
        calls.first.url.queryParameters['proposito_id'],
        'eq.$closedPeriodId',
      );
      expect(calls.first.url.queryParameters['activo'], 'eq.true');
      expect(calls.last.url.queryParameters['id'], 'gt.$groupSnapshotId');
      expect(animals.first.knownCost, '200.123456789012345678901');
      expect(animals.last.knownCost, isNull);
      expect(
        () => GroupMeatBaseline.create(
          farmId: groupFarmId,
          groupId: groupId,
          purposeId: closedPeriodId,
          animals: animals,
          missingCosts: const {},
        ),
        throwsArgumentError,
      );
      final baseline = GroupMeatBaseline.create(
        farmId: groupFarmId,
        groupId: groupId,
        purposeId: closedPeriodId,
        animals: animals,
        missingCosts: {groupSnapshotId: '0'},
      );
      final rows = baseline.toRpcParams()['p_costos'] as List;
      expect(rows.first['costo_adquisicion'], '200.123456789012345678901');
      expect(rows.last['costo_adquisicion'], '0');
    },
  );

  test(
    'baseline rejects other farm, purpose, empty and known-cost overrides',
    () {
      const animal = GroupMeatBaselineAnimal(
        id: openPeriodId,
        farmId: groupFarmId,
        groupId: groupId,
        purposeId: closedPeriodId,
        bracelet: 1,
        knownCost: '0.123456789012345678',
      );
      expect(
        () => GroupMeatBaseline.create(
          farmId: otherGroupFarmId,
          groupId: groupId,
          purposeId: closedPeriodId,
          animals: const [animal],
          missingCosts: const {},
        ),
        throwsArgumentError,
      );
      expect(
        () => GroupMeatBaseline.create(
          farmId: groupFarmId,
          groupId: groupId,
          purposeId: openPeriodId,
          animals: const [animal],
          missingCosts: const {},
        ),
        throwsArgumentError,
      );
      expect(
        () => GroupMeatBaseline.create(
          farmId: groupFarmId,
          groupId: groupId,
          purposeId: closedPeriodId,
          animals: const [],
          missingCosts: const {},
        ),
        throwsArgumentError,
      );
      expect(
        () => GroupMeatBaseline.create(
          farmId: groupFarmId,
          groupId: groupId,
          purposeId: closedPeriodId,
          animals: const [animal],
          missingCosts: const {openPeriodId: '100'},
        ),
        throwsArgumentError,
      );
    },
  );
}
