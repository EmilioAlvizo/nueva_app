import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/localization_extension.dart';
import '../providers/group_economics_providers.dart';
import '../widgets/group_economics_period_tile.dart';

class GroupEconomicsScreen extends ConsumerWidget {
  const GroupEconomicsScreen({required this.farmId, super.key});

  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final result = ref.watch(groupEconomicsListProvider(farmId));
    final notifier = ref.read(groupEconomicsListProvider(farmId).notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.financeGroupsTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.financeGroupsReadOnly),
                ),
                TextButton.icon(
                  onPressed: result.isLoading ? null : notifier.refresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.financeGroupsRefresh),
                ),
                Expanded(
                  child: switch (result) {
                    AsyncLoading() => Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: l10n.financeGroupsLoading,
                      ),
                    ),
                    AsyncError() => GroupEconomicsReadMessage(
                      message: l10n.financeGroupsError,
                      onRetry: notifier.refresh,
                    ),
                    AsyncData(:final value) => RefreshIndicator(
                      onRefresh: notifier.refresh,
                      child: ListView.builder(
                        key: PageStorageKey(farmId),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: value.page.items.length + 1,
                        itemBuilder: (context, index) {
                          if (index < value.page.items.length) {
                            final period = value.page.items[index];
                            return GroupEconomicsPeriodTile(
                              key: ValueKey(period.periodId),
                              period: period,
                            );
                          }
                          return Column(
                            children: [
                              if (value.page.items.isEmpty)
                                Text(l10n.financeGroupsEmpty),
                              Text(
                                l10n.financeGroupsReadPosition(
                                  value.page.readPosition,
                                ),
                              ),
                              if (value.isLoadingMore)
                                CircularProgressIndicator(
                                  semanticsLabel: l10n.financeGroupsLoading,
                                )
                              else if (value.appendFailed)
                                GroupEconomicsReadMessage(
                                  message: l10n.financeGroupsAppendError,
                                  onRetry: notifier.loadMore,
                                )
                              else if (value.page.nextCursor != null)
                                TextButton(
                                  onPressed: notifier.loadMore,
                                  child: Text(l10n.financeGroupsLoadMore),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GroupEconomicsReadMessage extends StatelessWidget {
  const GroupEconomicsReadMessage({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(message),
          TextButton(onPressed: onRetry, child: Text(l10n.financeGroupsRetry)),
        ],
      ),
    );
  }
}
