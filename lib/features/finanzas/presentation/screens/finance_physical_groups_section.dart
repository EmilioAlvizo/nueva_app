import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/feature_flags.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../animales/animales_provider.dart';
import '../../../animales/group_meat_baseline_sheet.dart';
import '../../../ciclos/presentation/providers/cycle_providers.dart';
import '../../../../core/testing/app_widget_keys.dart';
import '../../../model/grupo/grupo.dart';
import '../../domain/entities/group_economics.dart';
import '../providers/group_economics_providers.dart';
import '../widgets/meat_break_even_card.dart';

/// Inventory is authoritative for physical cards; the meat RPC only adds periods.
class FinancePhysicalGroupsSection extends ConsumerWidget {
  const FinancePhysicalGroupsSection({
    required this.farmId,
    required this.inventory,
    super.key,
  });

  final String farmId;
  final AsyncValue<List<Grupo>> inventory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canEdit =
        economicsV2Enabled &&
        (ref.watch(cycleAccessProvider(farmId)).value?.canEdit ?? false);
    final economics = economicsV2Enabled
        ? ref.watch(groupEconomicsListProvider(farmId))
        : null;
    final loaded = switch (economics) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final complete = loaded != null && loaded.page.nextCursor == null;
    final periodStatus = switch (economics) {
      AsyncData() when complete => null,
      AsyncData() => l10n.financePhysicalCoveragePending,
      AsyncLoading() => l10n.financeGroupsLoading,
      AsyncError() => l10n.financeGroupsError,
      null => l10n.financePhysicalEconomicsDisabled,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.financePhysicalGroupsHeading,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(l10n.financePhysicalGroupsScope),
        switch (inventory) {
          AsyncLoading() => const LinearProgressIndicator(),
          AsyncError() => Column(
            children: [
              Text(l10n.financePhysicalInventoryError),
              TextButton(
                onPressed: () => ref.invalidate(gruposProvider(farmId)),
                child: Text(l10n.financePhysicalInventoryRetry),
              ),
            ],
          ),
          AsyncData(:final value) => Column(
            children: [
              if (value.isEmpty) Text(l10n.financePhysicalInventoryEmpty),
              if (value.isEmpty)
                if (periodStatus case final status?) Text(status),
              for (final group in value)
                Card(
                  key: ValueKey(group.id),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          group.nombre,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (periodStatus case final status?) Text(status),
                        if (canEdit && group.granjaId == farmId)
                          TextButton(
                            key: ValueKey(
                              AppWidgetKeys.groupMeatBaselineAction(group.id),
                            ),
                            onPressed: () => showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (context) =>
                                  GroupMeatBaselineSheet(group: group),
                            ),
                            child: Text(l10n.groupMeatBaselineAction),
                          ),
                        if (loaded case final data?) ...[
                          if (complete &&
                              !data.page.items.any(
                                (period) => period.groupId == group.id,
                              ))
                            Text(l10n.financePhysicalNoMeatPeriods),
                          if (complete &&
                              data.page.items.any(
                                (period) => period.groupId == group.id,
                              ) &&
                              !data.page.items.any(
                                (period) =>
                                    period.groupId == group.id &&
                                    period.source == GroupMetricsSource.live,
                              ))
                            Text(l10n.financePhysicalNoActiveMeat),
                          for (final period in data.page.items.where(
                            (period) => period.groupId == group.id,
                          ))
                            MeatBreakEvenCard(
                              key: ValueKey((group.id, period.periodId)),
                              data: MeatBreakEvenCardDataMapper.mapGroupPeriod(
                                period: period,
                                groupName: group.nombre,
                                today: DateTime.now().toUtc(),
                                l10n: l10n,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              if (loaded case final data?
                  when data.page.items.any(
                    (period) =>
                        !value.any((group) => group.id == period.groupId),
                  )) ...[
                Text(l10n.financePhysicalUnmatchedPeriods),
                for (final period in data.page.items.where(
                  (period) => !value.any((group) => group.id == period.groupId),
                ))
                  MeatBreakEvenCard(
                    key: ValueKey(period.periodId),
                    data: MeatBreakEvenCardDataMapper.mapGroupPeriod(
                      period: period,
                      groupName: period.groupName,
                      today: DateTime.now().toUtc(),
                      l10n: l10n,
                    ),
                  ),
              ],
            ],
          ),
        },
        if (economics case AsyncError())
          TextButton(
            onPressed: () =>
                ref.read(groupEconomicsListProvider(farmId).notifier).refresh(),
            child: Text(l10n.financeGroupsRetry),
          ),
        if (loaded case final data?) ...[
          if (data.appendFailed) Text(l10n.financeGroupsAppendError),
          if (data.isLoadingMore)
            const LinearProgressIndicator()
          else if (data.page.nextCursor != null)
            TextButton(
              onPressed: () => ref
                  .read(groupEconomicsListProvider(farmId).notifier)
                  .loadMore(),
              child: Text(
                data.appendFailed
                    ? l10n.financeGroupsRetry
                    : l10n.financeGroupsLoadMore,
              ),
            ),
        ],
        if (economics != null)
          TextButton(
            onPressed: economics.isLoading
                ? null
                : () => ref
                      .read(groupEconomicsListProvider(farmId).notifier)
                      .refresh(),
            child: Text(l10n.financeGroupsRefresh),
          ),
      ],
    );
  }
}
