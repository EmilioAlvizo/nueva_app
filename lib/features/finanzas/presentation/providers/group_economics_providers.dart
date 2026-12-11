import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/supabase_group_economics_repository.dart';
import '../../domain/entities/group_economics.dart';
import '../../domain/repositories/group_economics_repository.dart';

part 'group_economics_providers.g.dart';

@Riverpod(keepAlive: true)
GroupEconomicsRepository groupEconomicsRepository(Ref ref) =>
    SupabaseGroupEconomicsRepository(Supabase.instance.client);

final class GroupEconomicsListState {
  const GroupEconomicsListState(
    this.page, {
    this.isLoadingMore = false,
    this.appendFailed = false,
  });

  final GroupEconomicsPage page;
  final bool isLoadingMore;
  final bool appendFailed;
}

Duration? _noRetry(int _, Object _) => null;

@Riverpod(retry: _noRetry)
class GroupEconomicsList extends _$GroupEconomicsList {
  int _generation = 0;

  @override
  Future<GroupEconomicsListState> build(String farmId) async {
    _generation++;
    final page = await ref
        .watch(groupEconomicsRepositoryProvider)
        .fetchPage(farmId);
    return GroupEconomicsListState(page);
  }

  Future<void> refresh() async {
    if (state.isLoading) return;
    final generation = ++_generation;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () async => GroupEconomicsListState(
        await ref.read(groupEconomicsRepositoryProvider).fetchPage(farmId),
      ),
    );
    if (!ref.mounted || generation != _generation) return;
    state = result;
  }

  Future<void> loadMore() async {
    if (state case AsyncData(:final value) when !value.isLoadingMore) {
      final cursor = value.page.nextCursor;
      if (cursor == null) return;
      final generation = _generation;
      state = AsyncData(
        GroupEconomicsListState(value.page, isLoadingMore: true),
      );
      try {
        final page = await ref
            .read(groupEconomicsRepositoryProvider)
            .fetchPage(farmId, cursor: cursor);
        if (!ref.mounted || generation != _generation) return;
        if (page.readPosition != value.page.readPosition ||
            page.nextCursor == cursor) {
          throw const FormatException(
            'Group economics cursor did not advance.',
          );
        }
        final periods = {
          for (final item in value.page.items) item.periodId: item,
          for (final item in page.items) item.periodId: item,
        };
        state = AsyncData(
          GroupEconomicsListState(
            GroupEconomicsPage(
              items: periods.values,
              readPosition: page.readPosition,
              nextCursor: page.nextCursor,
            ),
          ),
        );
      } on Object {
        if (!ref.mounted || generation != _generation) return;
        state = AsyncData(
          GroupEconomicsListState(value.page, appendFailed: true),
        );
      }
    }
  }
}
