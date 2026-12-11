import '../../domain/entities/group_economics.dart';

/// Strict boundary for group-economics.forward.v3; never substitutes cycle data.
abstract final class GroupEconomicsDecoder {
  static const _metricKeys = {
    GroupMetric.animalCount: 'animal_count',
    GroupMetric.activeAnimalCount: 'active_animal_count',
    GroupMetric.exitedAnimalCount: 'exited_animal_count',
    GroupMetric.soldAnimalCount: 'sold_animal_count',
    GroupMetric.feedSourceCount: 'feed_source_count',
    GroupMetric.feedKgTotal: 'feed_kg_total',
    GroupMetric.feedCost: 'feed_cost',
    GroupMetric.acquisitionCost: 'acquisition_cost',
    GroupMetric.directExpenseTotal: 'direct_expense_total',
    GroupMetric.saleCount: 'sale_count',
    GroupMetric.saleableKg: 'saleable_kg',
    GroupMetric.animalSaleRevenue: 'animal_sale_revenue',
    GroupMetric.totalCost: 'total_cost',
    GroupMetric.profit: 'profit',
    GroupMetric.realizedPricePerKg: 'realized_price_per_kg',
    GroupMetric.breakEvenKg: 'break_even_kg',
    GroupMetric.balancePerAnimal: 'balance_per_animal',
  };
  static const _nullableMetrics = {
    GroupMetric.realizedPricePerKg,
    GroupMetric.breakEvenKg,
    GroupMetric.balancePerAnimal,
  };

  static GroupEconomicsPage decode(
    Map<String, dynamic> json,
    String farmId, {
    required int pageSize,
    GroupEconomicsCursor? cursor,
  }) {
    _check(json['contract_version'] == 'group-economics.forward.v3');
    _check(json['item_version'] == 'group-economics-item.forward.v3');
    _check(json['cursor_version'] == 'period-start-id-position.v1');
    final position = _integer(json['read_position']);
    _check(
      position >= 0 && (cursor == null || position == cursor.readPosition),
    );
    final rawItems = json['items'] as List;
    _check(rawItems.length <= pageSize);
    final items = <GroupEconomicsPeriod>[];
    final ids = <String>{};
    (String, String)? previous = cursor == null
        ? null
        : (cursor.startsOn, cursor.periodId);
    for (final raw in rawItems) {
      final row = Map<String, dynamic>.from(raw as Map);
      final id = _id(row['period_id']);
      final startsOn = _date(row['starts_on']);
      final order = (row['starts_on'] as String, id);
      if (previous case final before?) {
        _check(
          order.$1.compareTo(before.$1) < 0 ||
              (order.$1 == before.$1 && order.$2.compareTo(before.$2) < 0),
        );
      }
      previous = order;
      _check(ids.add(id) && row['granja_id'] == farmId);
      _check(row['stable_key'] == 'group-period:$id');
      _check(row['purpose_code'] == 'carne');
      final purposeId = _id(row['purpose_id']);
      final startPosition = _integer(row['start_position']);
      _check(startPosition > 0 && startPosition <= position);
      final closed = row['status'] == 'closed';
      _check(closed || row['status'] == 'open');
      final source = closed
          ? GroupMetricsSource.snapshot
          : GroupMetricsSource.live;
      _check(row['metrics_source'] == source.name);
      final version = closed
          ? 'group-meat-snapshot.forward.v3'
          : 'group-economics.forward.v3';
      _check(row['metrics_version'] == version);
      final closedOn = closed ? _date(row['closed_on']) : null;
      final snapshotId = closed ? _id(row['snapshot_id']) : null;
      if (closed) {
        if (closedOn case final date?) _check(!date.isBefore(startsOn));
        _check(_integer(row['end_position']) >= startPosition);
      } else {
        _check(
          row['closed_on'] == null &&
              row['snapshot_id'] == null &&
              row['end_position'] == null,
        );
      }
      final values = row['metrics'] as Map;
      _check(values.length == _metricKeys.length);
      final metrics = <GroupMetric, num?>{};
      for (final entry in _metricKeys.entries) {
        _check(values.containsKey(entry.value));
        final value = values[entry.value];
        if (value == null && _nullableMetrics.contains(entry.key)) {
          metrics[entry.key] = null;
          continue;
        }
        _check(value is num && value.isFinite);
        final number = value as num;
        if (entry.key.isCount) _check(number is int && number >= 0);
        metrics[entry.key] = number;
      }
      items.add(
        GroupEconomicsPeriod(
          periodId: id,
          farmId: farmId,
          groupId: _id(row['group_id']),
          groupName: _text(row['group_name']),
          purposeId: purposeId,
          startsOn: startsOn,
          closedOn: closedOn,
          source: source,
          metricsVersion: version,
          snapshotId: snapshotId,
          metrics: metrics,
        ),
      );
    }
    _check(json['has_more'] is bool);
    GroupEconomicsCursor? next;
    if (json['has_more'] == true) {
      _check(items.isNotEmpty && position > 0);
      final raw = json['next_cursor'] as Map;
      final startsOn = raw['starts_on'];
      _date(startsOn);
      next = (
        startsOn: startsOn as String,
        periodId: _id(raw['period_id']),
        readPosition: _integer(raw['read_position']),
      );
      _check(
        next.readPosition == position &&
            next.periodId == items.last.periodId &&
            next.startsOn == (rawItems.last as Map)['starts_on'],
      );
    } else {
      _check(json['next_cursor'] == null);
    }
    return GroupEconomicsPage(
      items: items,
      readPosition: position,
      nextCursor: next,
    );
  }

  static String _text(Object? value) {
    _check(value is String && value.trim().isNotEmpty);
    return value as String;
  }

  static String _id(Object? value) {
    final text = _text(value);
    _check(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      ).hasMatch(text),
    );
    return text;
  }

  static int _integer(Object? value) {
    _check(value is int);
    return value as int;
  }

  static DateTime _date(Object? value) {
    final text = _text(value);
    _check(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text));
    final date = DateTime.parse(text);
    _check(date.toIso8601String().startsWith('${text}T'));
    return date;
  }

  static void _check(bool condition) {
    if (!condition) {
      throw const FormatException('Invalid Group economics response.');
    }
  }
}
