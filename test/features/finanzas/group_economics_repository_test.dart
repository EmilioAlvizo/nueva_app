// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rancho/features/finanzas/data/models/group_economics_decoder.dart';
import 'package:rancho/features/finanzas/data/repositories/supabase_group_economics_repository.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'fixtures/group_economics_fixtures.dart';

void main() {
  test(
    'RPC sends exactly five parameters, null initial cursor, then server cursor',
    () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'test-only-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            jsonEncode(
              groupPageJson(
                items: [groupPeriodJson(closed: requests.length == 2)],
                hasMore: requests.length == 1,
              ),
            ),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      client.auth.stopAutoRefresh();
      addTearDown(client.dispose);
      final repository = SupabaseGroupEconomicsRepository(client);

      final first = await repository.fetchPage(groupFarmId);
      final second = await repository.fetchPage(
        groupFarmId,
        cursor: first.nextCursor,
      );

      expect(requests, hasLength(2));
      for (final request in requests) {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/rpc/list_group_economics');
      }
      expect(jsonDecode(requests[0].body), {
        'p_granja_id': groupFarmId,
        'p_page_size': 25,
        'p_cursor_starts_on': null,
        'p_cursor_period_id': null,
        'p_cursor_read_position': null,
      });
      expect(jsonDecode(requests[1].body), {
        'p_granja_id': groupFarmId,
        'p_page_size': 25,
        'p_cursor_starts_on': '2026-09-01',
        'p_cursor_period_id': openPeriodId,
        'p_cursor_read_position': 3,
      });
      expect(first.items.single.source, GroupMetricsSource.live);
      expect(first.items.single.closedOn, isNull);
      expect(first.items.single.metrics[GroupMetric.breakEvenKg], isNull);
      expect(first.items.single.metrics[GroupMetric.animalSaleRevenue], 0);
      expect(second.items.single.source, GroupMetricsSource.snapshot);
      expect(second.items.single.groupName, 'Historic meat group');
      expect(second.items.single.snapshotId, groupSnapshotId);
      expect(second.items.single.closedOn, DateTime(2026, 8, 31));
      expect(second.items.single.metrics[GroupMetric.totalCost], 325);
      expect(second.items.single.metrics[GroupMetric.profit], -75);
      expect(second.items.single.metrics[GroupMetric.breakEvenKg], 6.5);
      expect(second.nextCursor, isNull);
    },
  );

  test('empty API page preserves server read position zero', () {
    final page = GroupEconomicsDecoder.decode(
      groupPageJson(items: [], position: 0),
      groupFarmId,
      pageSize: 25,
    );
    expect(page.items, isEmpty);
    expect(page.readPosition, 0);
    expect(page.nextCursor, isNull);
  });

  test('forbidden backend read propagates without a legacy fallback', () async {
    var requestCount = 0;
    final client = SupabaseClient(
      'https://example.invalid',
      'test-only-key',
      httpClient: MockClient((request) async {
        requestCount++;
        return http.Response(
          jsonEncode({'code': '42501', 'message': 'Forbidden Group read'}),
          403,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
    client.auth.stopAutoRefresh();
    addTearDown(client.dispose);
    await expectLater(
      SupabaseGroupEconomicsRepository(client).fetchPage(groupFarmId),
      throwsA(
        isA<PostgrestException>().having(
          (error) => error.code,
          'code',
          '42501',
        ),
      ),
    );
    expect(requestCount, 1);
  });

  final malformedRows = <String, void Function(Map<String, Object?>)>{
    'another farm': (row) => row['granja_id'] = otherGroupFarmId,
    'another purpose': (row) => row['purpose_code'] = 'postura',
    'bad stable identity': (row) => row['stable_key'] = 'cycle:$openPeriodId',
    'bad UUID': (row) => row['group_id'] = 'cycle-1',
    'normalized invalid date': (row) => row['starts_on'] = '2026-02-31',
    'snapshot claimed by open period': (row) =>
        row['metrics_source'] = 'snapshot',
    'missing snapshot': (row) {
      row['status'] = 'closed';
    },
    'unknown metrics version': (row) => row['metrics_version'] = 'v-next',
    'missing metric': (row) => (row['metrics'] as Map).remove('profit'),
    'null required metric': (row) =>
        (row['metrics'] as Map)['total_cost'] = null,
    'non-numeric metric': (row) => (row['metrics'] as Map)['profit'] = '325',
    'fractional count': (row) => (row['metrics'] as Map)['sale_count'] = 1.5,
  };
  for (final entry in malformedRows.entries) {
    test('rejects ${entry.key} instead of fabricating results', () {
      final row = groupPeriodJson();
      entry.value(row);
      expect(
        () => GroupEconomicsDecoder.decode(
          groupPageJson(items: [row]),
          groupFarmId,
          pageSize: 25,
        ),
        throwsFormatException,
      );
    });
  }

  test('rejects partial cursor and mismatched read position', () {
    final json = groupPageJson(items: [groupPeriodJson()], hasMore: true);
    (json['next_cursor'] as Map).remove('read_position');
    expect(
      () => GroupEconomicsDecoder.decode(json, groupFarmId, pageSize: 25),
      throwsFormatException,
    );
    expect(
      () => GroupEconomicsDecoder.decode(
        groupPageJson(items: [groupPeriodJson(closed: true)], position: 4),
        groupFarmId,
        pageSize: 25,
        cursor: groupPage(hasMore: true).nextCursor,
      ),
      throwsFormatException,
    );
  });

  test('rejects repeated cursor page, duplicate periods and wrong version', () {
    final json = groupPageJson(items: [groupPeriodJson()], hasMore: true);
    expect(
      () => GroupEconomicsDecoder.decode(
        json,
        groupFarmId,
        pageSize: 25,
        cursor: groupPage(hasMore: true).nextCursor,
      ),
      throwsFormatException,
    );
    expect(
      () => GroupEconomicsDecoder.decode(
        groupPageJson(items: [groupPeriodJson(), groupPeriodJson()]),
        groupFarmId,
        pageSize: 25,
      ),
      throwsFormatException,
    );
    json['contract_version'] = 'old';
    expect(
      () => GroupEconomicsDecoder.decode(json, groupFarmId, pageSize: 25),
      throwsFormatException,
    );
  });
}
