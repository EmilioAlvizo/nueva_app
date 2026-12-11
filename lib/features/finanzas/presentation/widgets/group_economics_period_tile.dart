import 'package:flutter/material.dart';

import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/primitive_formatting_extensions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/group_economics.dart';

class GroupEconomicsPeriodTile extends StatelessWidget {
  const GroupEconomicsPeriodTile({required this.period, super.key});

  final GroupEconomicsPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final closedOn = period.closedOn;
    final provenance = switch (period.source) {
      GroupMetricsSource.live => l10n.financeGroupsLive,
      GroupMetricsSource.snapshot => l10n.financeGroupsSnapshot,
    };
    return Card(
      child: ExpansionTile(
        title: Text(period.groupName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.financeGroupsPeriod(
                period.startsOn.formatShortDate(l10n),
                closedOn == null
                    ? l10n.financeGroupsOpenUntil
                    : closedOn.formatShortDate(l10n),
              ),
            ),
            Text(provenance),
          ],
        ),
        childrenPadding: const EdgeInsets.all(16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final metric in [
            GroupMetric.totalCost,
            GroupMetric.animalSaleRevenue,
            GroupMetric.profit,
            ...GroupMetric.values.where(
              (metric) =>
                  metric != GroupMetric.totalCost &&
                  metric != GroupMetric.animalSaleRevenue &&
                  metric != GroupMetric.profit,
            ),
          ])
            GroupEconomicsMetricRow(
              label: l10n.financeGroupsMetric(metric.name),
              value: GroupEconomicsMetricFormatter.format(
                metric,
                period.metrics[metric],
                l10n,
              ),
            ),
          const Divider(),
          Text(l10n.financeGroupsMetricsVersion(period.metricsVersion)),
          if (period.snapshotId case final snapshotId?)
            Text(l10n.financeGroupsSnapshotReference(snapshotId)),
        ],
      ),
    );
  }
}

class GroupEconomicsMetricRow extends StatelessWidget {
  const GroupEconomicsMetricRow({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        Text(label),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}

abstract final class GroupEconomicsMetricFormatter {
  static String format(GroupMetric metric, num? value, AppLocalizations l10n) {
    if (value == null) return l10n.financeGroupsUnavailable;
    if (metric.isCount) return value.formatInteger(l10n);
    if (metric.isWeight) return value.formatDecimal(l10n);
    return value.formatCurrency(l10n);
  }
}
