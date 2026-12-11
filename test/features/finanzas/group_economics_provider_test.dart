import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/finanzas/presentation/providers/group_economics_providers.dart';

import 'fixtures/group_economics_fixtures.dart';

void main() {
  test(
    'initial loading, failure, retry and empty results stay farm scoped',
    () async {
      final repository = PendingGroupRepository();
      final container = ProviderContainer.test(
        overrides: [
          groupEconomicsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      final provider = groupEconomicsListProvider(groupFarmId);
      container.listen(provider, (_, _) {});
      expect(container.read(provider).isLoading, isTrue);
      final failed = expectLater(
        container.read(provider.future),
        throwsA(isA<StateError>()),
      );
      repository.pending.single.completeError(
        StateError('private backend details'),
      );
      await failed;
      expect(container.read(provider).hasError, isTrue);
      final retry = container.read(provider.notifier).refresh();
      expect(container.read(provider).isLoading, isTrue);
      repository.pending.last.complete(
        GroupEconomicsPage(items: [], readPosition: 0, nextCursor: null),
      );
      await retry;
      expect(container.read(provider).requireValue.page.items, isEmpty);
      expect(repository.requests.map((r) => r.farmId), [
        groupFarmId,
        groupFarmId,
      ]);
      expect(repository.requests.map((r) => r.cursor), [null, null]);
    },
  );

  test(
    'append is single-flight; failure retains rows and retry uses same cursor',
    () async {
      final repository = PendingGroupRepository();
      final container = ProviderContainer.test(
        overrides: [
          groupEconomicsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      final provider = groupEconomicsListProvider(groupFarmId);
      container.listen(provider, (_, _) {});
      repository.pending.single.complete(groupPage(hasMore: true));
      await container.read(provider.future);
      final notifier = container.read(provider.notifier);
      final append = notifier.loadMore();
      await notifier.loadMore();
      expect(repository.requests, hasLength(2));
      expect(container.read(provider).requireValue.isLoadingMore, isTrue);
      repository.pending.last.completeError(StateError('offline'));
      await append;
      final failed = container.read(provider).requireValue;
      expect(failed.page.items.single.periodId, openPeriodId);
      expect(failed.appendFailed, isTrue);
      expect(failed.isLoadingMore, isFalse);
      final retry = notifier.loadMore();
      expect(repository.requests[1].cursor, repository.requests[2].cursor);
      repository.pending.last.complete(groupPage(closed: true));
      await retry;
      expect(
        container.read(provider).requireValue.page.items.map((r) => r.periodId),
        [openPeriodId, closedPeriodId],
      );
      await notifier.loadMore();
      expect(repository.requests, hasLength(3));
    },
  );

  test(
    'refresh supersedes outstanding append and starts with null cursor',
    () async {
      final repository = PendingGroupRepository();
      final container = ProviderContainer.test(
        overrides: [
          groupEconomicsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      final provider = groupEconomicsListProvider(groupFarmId);
      container.listen(provider, (_, _) {});
      repository.pending.single.complete(groupPage(hasMore: true));
      await container.read(provider.future);
      final notifier = container.read(provider.notifier);
      final append = notifier.loadMore();
      final refresh = notifier.refresh();
      expect(repository.requests.last.cursor, isNull);
      repository.pending.last.complete(groupPage());
      await refresh;
      repository.pending[1].complete(groupPage(closed: true));
      await append;
      expect(
        container.read(provider).requireValue.page.items.single.periodId,
        openPeriodId,
      );
      expect(container.read(provider).requireValue.page.nextCursor, isNull);
    },
  );

  test(
    'deduplicates by period, not group, and refuses a repeated cursor',
    () async {
      final repository = PendingGroupRepository();
      final container = ProviderContainer.test(
        overrides: [
          groupEconomicsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      final provider = groupEconomicsListProvider(groupFarmId);
      container.listen(provider, (_, _) {});
      repository.pending.single.complete(groupPage(hasMore: true));
      await container.read(provider.future);
      final notifier = container.read(provider.notifier);
      final repeated = notifier.loadMore();
      repository.pending.last.complete(groupPage(hasMore: true));
      await repeated;
      expect(container.read(provider).requireValue.appendFailed, isTrue);
      final retry = notifier.loadMore();
      repository.pending.last.complete(
        GroupEconomicsPage(
          items: [...groupPage().items, ...groupPage(closed: true).items],
          readPosition: 3,
          nextCursor: null,
        ),
      );
      await retry;
      final rows = container.read(provider).requireValue.page.items;
      expect(rows.map((r) => r.periodId), [openPeriodId, closedPeriodId]);
      expect(rows.map((r) => r.groupId).toSet(), {groupId});
    },
  );

  test(
    'farm families isolate late responses and safely dispose pending appends',
    () async {
      final repository = PendingGroupRepository();
      final container = ProviderContainer.test(
        overrides: [
          groupEconomicsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      final a = groupEconomicsListProvider(groupFarmId);
      final b = groupEconomicsListProvider(otherGroupFarmId);
      final sub = container.listen(a, (_, _) {});
      container.listen(b, (_, _) {});
      repository.pending[1].complete(groupPage(farmId: otherGroupFarmId));
      await container.read(b.future);
      repository.pending[0].complete(groupPage(hasMore: true));
      await container.read(a.future);
      expect(
        container.read(b).requireValue.page.items.single.farmId,
        otherGroupFarmId,
      );
      final append = container.read(a.notifier).loadMore();
      sub.close();
      await container.pump();
      repository.pending.last.complete(groupPage(closed: true));
      await append;
      expect(
        container.read(b).requireValue.page.items.single.farmId,
        otherGroupFarmId,
      );
    },
  );
}
