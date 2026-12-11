import 'dart:async';

import 'package:rancho/features/finanzas/data/models/group_economics_decoder.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/finanzas/domain/repositories/group_economics_repository.dart';

const groupFarmId = '11111111-1111-4111-8111-111111111111';
const otherGroupFarmId = '22222222-2222-4222-8222-222222222222';
const groupId = '33333333-3333-4333-8333-333333333333';
const openPeriodId = '44444444-4444-4444-8444-444444444444';
const closedPeriodId = '55555555-5555-4555-8555-555555555555';
const groupSnapshotId = '66666666-6666-4666-8666-666666666666';

Map<String, Object?> groupPeriodJson({
  bool closed = false,
  String farmId = groupFarmId,
}) => {
  'stable_key': 'group-period:${closed ? closedPeriodId : openPeriodId}',
  'period_id': closed ? closedPeriodId : openPeriodId,
  'granja_id': farmId,
  'group_id': groupId,
  'purpose_id': '77777777-7777-4777-8777-777777777777',
  'group_name': closed ? 'Historic meat group' : 'Current meat group',
  'purpose_code': 'carne',
  'starts_on': closed ? '2026-08-01' : '2026-09-01',
  'closed_on': closed ? '2026-08-31' : null,
  'start_position': closed ? 1 : 3,
  'end_position': closed ? 2 : null,
  'status': closed ? 'closed' : 'open',
  'metrics_source': closed ? 'snapshot' : 'live',
  'metrics_version': closed
      ? 'group-meat-snapshot.forward.v3'
      : 'group-economics.forward.v3',
  'snapshot_id': closed ? groupSnapshotId : null,
  'metrics': <String, Object?>{
    'animal_count': 4,
    'active_animal_count': closed ? 0 : 4,
    'exited_animal_count': closed ? 4 : 0,
    'sold_animal_count': closed ? 4 : 0,
    'feed_source_count': 1,
    'feed_kg_total': 10,
    'feed_cost': 200,
    'acquisition_cost': 100,
    'direct_expense_total': 25,
    'sale_count': closed ? 1 : 0,
    'saleable_kg': closed ? 5 : 0,
    'animal_sale_revenue': closed ? 250 : 0,
    'total_cost': 325,
    'profit': closed ? -75 : -325,
    'realized_price_per_kg': closed ? 50 : null,
    'break_even_kg': closed ? 6.5 : null,
    'balance_per_animal': closed ? -18.75 : -81.25,
  },
};

Map<String, dynamic> groupPageJson({
  required List<Map<String, Object?>> items,
  bool hasMore = false,
  int position = 3,
}) => {
  'contract_version': 'group-economics.forward.v3',
  'item_version': 'group-economics-item.forward.v3',
  'cursor_version': 'period-start-id-position.v1',
  'read_position': position,
  'items': items,
  'has_more': hasMore,
  'next_cursor': hasMore
      ? {
          'starts_on': items.last['starts_on'],
          'period_id': items.last['period_id'],
          'read_position': position,
        }
      : null,
};

GroupEconomicsPage groupPage({
  bool closed = false,
  bool hasMore = false,
  String farmId = groupFarmId,
}) => GroupEconomicsDecoder.decode(
  groupPageJson(
    items: [groupPeriodJson(closed: closed, farmId: farmId)],
    hasMore: hasMore,
  ),
  farmId,
  pageSize: 25,
);

final class PendingGroupRepository implements GroupEconomicsRepository {
  final requests = <({String farmId, GroupEconomicsCursor? cursor})>[];
  final pending = <Completer<GroupEconomicsPage>>[];

  @override
  Future<GroupEconomicsPage> fetchPage(
    String farmId, {
    GroupEconomicsCursor? cursor,
  }) {
    requests.add((farmId: farmId, cursor: cursor));
    final completer = Completer<GroupEconomicsPage>();
    pending.add(completer);
    return completer.future;
  }
}

final class EmptyGroupRepository implements GroupEconomicsRepository {
  @override
  Future<GroupEconomicsPage> fetchPage(
    String farmId, {
    GroupEconomicsCursor? cursor,
  }) async => GroupEconomicsPage(items: [], readPosition: 0, nextCursor: null);
}
