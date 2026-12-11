import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../comida/comida_provider.dart';
import '../finanzas/presentation/providers/finances_providers.dart';
import '../finanzas/presentation/providers/group_economics_providers.dart';
import 'animales_provider.dart';
import 'group_meat_admission.dart';
import 'group_meat_baseline.dart';
import 'group_meat_repository.dart';
import 'group_meat_sale.dart';
import '../ciclos/presentation/providers/cycle_providers.dart';
import '../comida/group_feed_operation.dart';

part 'group_meat_providers.g.dart';

@Riverpod(keepAlive: true)
GroupMeatRepository groupMeatRepository(Ref ref) =>
    SupabaseGroupMeatRepository(Supabase.instance.client);

Duration? _noRetry(int _, Object _) => null;

@Riverpod(retry: _noRetry)
Future<List<GroupMeatBaselineAnimal>> groupMeatBaselineAnimals(
  Ref ref,
  String farmId,
  String groupId,
  String purposeId,
) => ref
    .watch(groupMeatRepositoryProvider)
    .baselineAnimals(farmId: farmId, groupId: groupId, purposeId: purposeId);

@riverpod
class GroupMeatMutation extends _$GroupMeatMutation {
  @override
  Future<void> build(String farmId) async {}

  Future<void> sell(GroupMeatSale request, {String? cycleId}) => _run(
    request.farmId,
    () => ref.read(groupMeatRepositoryProvider).sell(request),
    saleRequest: request,
    cycleId: cycleId,
  );

  Future<void> writeFeed(GroupFeedOperation request) => _run(
    request.farmId,
    () => ref.read(groupMeatRepositoryProvider).writeFeed(request),
    foodOnly: true,
  );

  Future<void> admit(GroupMeatAdmission request) => _run(
    request.farmId,
    () => ref.read(groupMeatRepositoryProvider).admit(request),
  );

  Future<void> activateBaseline(GroupMeatBaseline request) => _run(
    request.farmId,
    () => ref.read(groupMeatRepositoryProvider).activateBaseline(request),
  );

  Future<void> _run(
    String requestFarmId,
    Future<Object?> Function() operation, {
    bool foodOnly = false,
    GroupMeatSale? saleRequest,
    String? cycleId,
  }) async {
    if (requestFarmId != farmId) {
      throw ArgumentError('Native mutation farm differs');
    }
    if (state.isLoading) {
      throw StateError('A native mutation is already pending');
    }
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await operation();
      if (!ref.mounted) return;
      if (foodOnly) {
        ref
          ..invalidate(foodMixturesProvider(farmId))
          ..invalidate(financeExpensesProvider(farmId))
          ..invalidate(breakEvenPointsProvider(farmId))
          ..invalidate(groupEconomicsListProvider(farmId));
        return;
      }
      ref
        ..invalidate(gruposProvider(farmId))
        ..invalidate(animalesProvider(farmId))
        ..invalidate(bajasAnimalesProvider(farmId))
        ..invalidate(conteosGruposProvider(farmId))
        ..invalidate(noGroupOverviewProvider(farmId))
        ..invalidate(altaDistributionsProvider(farmId))
        ..invalidate(foodGroupsProvider(farmId))
        ..invalidate(foodMixturesProvider(farmId))
        ..invalidate(financeExpensesProvider(farmId))
        ..invalidate(groupEconomicsListProvider(farmId));
      if (saleRequest == null) {
        ref
          ..invalidate(lotesDeGrupoProvider)
          ..invalidate(altasByFarmProvider)
          ..invalidate(availableBraceletsProvider)
          ..invalidate(groupMeatBaselineAnimalsProvider);
      } else {
        ref
          ..invalidate(lotesDeGrupoProvider(saleRequest.groupId))
          ..invalidate(altasByFarmProvider(AltasQuery(granjaId: farmId)))
          ..invalidate(
            availableBraceletsProvider(
              BraceletAvailabilityQuery(
                granjaId: farmId,
                tipoAnimalId: saleRequest.typeId,
              ),
            ),
          )
          ..invalidate(
            groupMeatBaselineAnimalsProvider(
              farmId,
              saleRequest.groupId,
              saleRequest.purposeId,
            ),
          )
          ..invalidate(breakEvenPointsProvider(farmId))
          ..invalidate(economicsV2CycleSummariesProvider(farmId))
          ..invalidate(economicsV2CyclesProvider(farmId));
        final affectedCycleId =
            cycleId ?? ref.read(financeCyclesWorkflowProvider(farmId)).cycleId;
        if (affectedCycleId != null) {
          ref
            ..invalidate(
              economicsV2CycleMembersProvider(farmId, affectedCycleId),
            )
            ..invalidate(
              economicsV2CycleDetailProvider(farmId, affectedCycleId),
            )
            ..invalidate(economicsV2CycleFeedsProvider(farmId, affectedCycleId))
            ..invalidate(
              economicsV2CycleReadinessProvider(farmId, affectedCycleId),
            );
        }
      }
    });
    if (!ref.mounted) return;
    state = result;
    if (result case AsyncError(:final error, :final stackTrace)) {
      if (foodOnly && error is PostgrestException && error.code == '40001') {
        ref
          ..invalidate(foodMixturesProvider(farmId))
          ..invalidate(financeExpensesProvider(farmId))
          ..invalidate(breakEvenPointsProvider(farmId))
          ..invalidate(groupEconomicsListProvider(farmId));
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
