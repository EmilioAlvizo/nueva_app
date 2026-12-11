// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:rancho/features/comida/group_feed_operation.dart';
import 'package:rancho/features/comida/comida_models.dart';
import '../finanzas/fixtures/group_economics_fixtures.dart';

const feedId = '88888888-8888-4888-8888-888888888888';
const assignmentToken = '2026-12-04T12:00:00.123456+00:00';
Map<String, Object?> feedContext({bool closed = false, bool canEdit = true}) =>
    {
      'contract_version': 'group-feed-edit-context.v1',
      'source_kind': 'farmGroup',
      'granja_id': groupFarmId,
      'group_id': groupId,
      'can_edit': canEdit,
      'mixture': {
        'id': feedId,
        'granja_id': groupFarmId,
        'grupo_id': groupId,
        'group_meat_period_id': null,
        'group_feed_meat_exempt': true,
        'fecha_inicio': '2026-09-01',
        'fecha_termino': null,
        'updated_at': '2026-12-01T10:00:00Z',
      },
      'assignment': {
        'period_id': openPeriodId,
        'status': closed ? 'closed' : 'open',
        'updated_at': assignmentToken,
      },
      'components': [
        {
          'component': {
            'id': groupSnapshotId,
            'mezcla_id': feedId,
            'granja_id': groupFarmId,
            'comida_id': closedPeriodId,
            'cantidad': 2.75,
          },
          'food': {
            'id': closedPeriodId,
            'granja_id': groupFarmId,
            'cat_comida_id': groupSnapshotId,
            'precio': 31.125,
            'cantidad': 2.75,
          },
        },
      ],
    };

void main() {
  test(
    'cold null-header capture uses context allocation clock, not mixture clock',
    () async {
      final calls = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-key',
        httpClient: MockClient((request) async {
          calls.add(request);
          return http.Response(
            jsonEncode(
              request.url.path.endsWith('obtener_contexto_mezcla_grupo_v1')
                  ? feedContext()
                  : {
                      'contract_version': 'group-economics.forward.v3',
                      'operation_id': jsonDecode(
                        request.body,
                      )['p_operation_id'],
                      'period_id': openPeriodId,
                      'mixture_id': feedId,
                      'updated_at': '2026-12-04T13:00:00Z',
                    },
            ),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      final repository = SupabaseGroupMeatRepository(client);
      final context = await repository.feedContext(groupFarmId, feedId);
      expect(context.assignmentUpdatedAt, assignmentToken);
      expect(context.headerUpdatedAt, DateTime.utc(2026, 12, 1, 10));
      final input = MixtureInput(
        mixtureId: feedId,
        farmId: groupFarmId,
        groupId: groupId,
        startDate: DateTime(2026, 9, 1),
        ingredients: const [
          MixtureIngredientInput(
            categoryId: groupSnapshotId,
            quantityKg: 2.75,
            totalCost: 31.125,
          ),
        ],
      );
      final request = GroupFeedOperation.update(context: context, input: input);
      await repository.writeFeed(request);
      await repository.writeFeed(request);
      expect(calls.map((call) => call.url.path), [
        '/rest/v1/rpc/obtener_contexto_mezcla_grupo_v1',
        '/rest/v1/rpc/actualizar_mezcla_grupo_v1',
        '/rest/v1/rpc/actualizar_mezcla_grupo_v1',
      ]);
      final params = jsonDecode(calls[1].body) as Map;
      expect(
        params.keys,
        unorderedEquals([
          'p_mezcla_id',
          'p_granja_id',
          'p_operation_id',
          'p_period_id',
          'p_expected_updated_at',
          'p_fecha_inicio',
          'p_fecha_termino',
          'p_grupo_id',
          'p_ingredientes',
        ]),
      );
      expect(params['p_expected_updated_at'], assignmentToken);
      expect(params['p_ingredientes'], [
        {
          'categoria_id': groupSnapshotId,
          'cantidad_kg': 2.75,
          'costo_total': 31.125,
        },
      ]);
      expect(calls[1].body, calls[2].body);
      final deletion = GroupFeedOperation.delete(context);
      await repository.writeFeed(deletion);
      expect(
        jsonDecode(calls.last.body)['p_expected_updated_at'],
        assignmentToken,
      );
    },
  );

  test(
    'closed/viewer contexts cannot construct a mutation; cross-farm input rejected',
    () {
      for (final json in [
        feedContext(closed: true),
        feedContext(canEdit: false),
      ]) {
        final context = GroupFeedEditContext.decode(json, groupFarmId, feedId);
        expect(() => GroupFeedOperation.delete(context), throwsStateError);
      }
      final context = GroupFeedEditContext.decode(
        feedContext(),
        groupFarmId,
        feedId,
      );
      expect(
        () => GroupFeedOperation.update(
          context: context,
          input: MixtureInput(
            mixtureId: feedId,
            farmId: otherGroupFarmId,
            groupId: groupId,
            startDate: DateTime(2026, 9, 1),
            ingredients: const [
              MixtureIngredientInput(
                categoryId: groupSnapshotId,
                quantityKg: 1,
                totalCost: 0,
              ),
            ],
          ),
        ),
        throwsArgumentError,
      );
    },
  );

  test(
    'native permission error issues exactly one RPC, with no legacy writes',
    () async {
      final calls = <String>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-key',
        httpClient: MockClient((request) async {
          calls.add(request.url.path);
          return http.Response(
            jsonEncode({'code': '42501', 'message': 'PRIVATE'}),
            403,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      await expectLater(
        SupabaseGroupMeatRepository(client).writeFeed(
          GroupFeedOperation.delete(
            GroupFeedEditContext.decode(feedContext(), groupFarmId, feedId),
          ),
        ),
        throwsA(isA<PostgrestException>()),
      );
      expect(calls, ['/rest/v1/rpc/eliminar_mezcla_grupo_v1']);
    },
  );
}
