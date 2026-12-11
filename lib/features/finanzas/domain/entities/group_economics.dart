enum GroupMetricsSource { live, snapshot }

enum GroupMetric {
  animalCount,
  activeAnimalCount,
  exitedAnimalCount,
  soldAnimalCount,
  feedSourceCount,
  feedKgTotal,
  feedCost,
  acquisitionCost,
  directExpenseTotal,
  saleCount,
  saleableKg,
  animalSaleRevenue,
  totalCost,
  profit,
  realizedPricePerKg,
  breakEvenKg,
  balancePerAnimal;

  bool get isCount => switch (this) {
    animalCount ||
    activeAnimalCount ||
    exitedAnimalCount ||
    soldAnimalCount ||
    feedSourceCount ||
    saleCount => true,
    _ => false,
  };

  bool get isWeight => switch (this) {
    feedKgTotal || saleableKg || breakEvenKg => true,
    _ => false,
  };
}

typedef GroupEconomicsCursor = ({
  String startsOn,
  String periodId,
  int readPosition,
});

final class GroupEconomicsPeriod {
  GroupEconomicsPeriod({
    required this.periodId,
    required this.farmId,
    required this.groupId,
    required this.groupName,
    required this.purposeId,
    required this.startsOn,
    required this.closedOn,
    required this.source,
    required this.metricsVersion,
    required this.snapshotId,
    required Map<GroupMetric, num?> metrics,
  }) : metrics = Map.unmodifiable(metrics);

  final String periodId;
  final String farmId;
  final String groupId;
  final String groupName;
  final String purposeId;
  final DateTime startsOn;
  final DateTime? closedOn;
  final GroupMetricsSource source;
  final String metricsVersion;
  final String? snapshotId;
  final Map<GroupMetric, num?> metrics;
}

final class GroupEconomicsPage {
  GroupEconomicsPage({
    required Iterable<GroupEconomicsPeriod> items,
    required this.readPosition,
    required this.nextCursor,
  }) : items = List.unmodifiable(items);

  final List<GroupEconomicsPeriod> items;
  final int readPosition;
  final GroupEconomicsCursor? nextCursor;
}
