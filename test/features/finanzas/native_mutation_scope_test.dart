import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rancho/features/animales/group_meat_providers.dart';
import 'package:rancho/features/animales/group_meat_repository.dart';
import 'package:rancho/features/animales/group_meat_sale.dart';
import 'package:rancho/features/animales/animales_provider.dart';
import 'package:rancho/features/animales/animales_repository.dart'
    show AnimalesRepository, ConteoGrupo;
import 'package:rancho/features/model/animal/animal.dart';
import 'package:rancho/features/model/bajaAnimal/baja_animal.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_models.dart';
import 'package:rancho/features/ciclos/domain/economics_v2_repository.dart';
import 'package:rancho/features/ciclos/presentation/providers/cycle_providers.dart';
import 'package:rancho/features/finanzas/data/models/group_economics_decoder.dart';
import '../animales/native_group_sale_ui_test.dart'
    show saleAnimal, saleReceiptJson;
import 'package:rancho/features/comida/comida_models.dart';
import 'package:rancho/features/comida/comida_provider.dart';
import 'package:rancho/features/comida/comida_repository.dart';
import 'package:rancho/features/comida/group_feed_operation.dart';
import 'package:rancho/features/finanzas/domain/entities/break_even_point.dart';
import 'package:rancho/features/finanzas/domain/entities/finance_expense.dart';
import 'package:rancho/features/finanzas/domain/entities/group_economics.dart';
import 'package:rancho/features/finanzas/domain/repositories/finances_repository.dart';
import 'package:rancho/features/finanzas/domain/repositories/group_economics_repository.dart';
import 'package:rancho/features/finanzas/presentation/providers/finances_providers.dart';
import 'package:rancho/features/finanzas/presentation/providers/group_economics_providers.dart';
import 'fixtures/group_economics_fixtures.dart';

void main() {
  test(
    'food and extra mutations reconcile all four projections in only the selected farm',
    () async {
      final finances = _Finances();
      final food = _Food();
      final groups = _Groups();
      final native = _Native()..onSale = () => groups.closed = true;
      final inventory = _Inventory();
      final cycles = _Cycles();
      final container = ProviderContainer.test(
        overrides: [
          financesRepositoryProvider.overrideWithValue(finances),
          comidaRepositoryProvider.overrideWithValue(food),
          groupEconomicsRepositoryProvider.overrideWithValue(groups),
          groupMeatRepositoryProvider.overrideWithValue(native),
          animalesRepositoryProvider.overrideWithValue(inventory),
          economicsV2RepositoryProvider.overrideWithValue(cycles),
        ],
      );
      for (final farm in [groupFarmId, otherGroupFarmId]) {
        container.listen(financeExpensesProvider(farm), (_, _) {});
        container.listen(breakEvenPointsProvider(farm), (_, _) {});
        container.listen(foodMixturesProvider(farm), (_, _) {});
        container.listen(groupEconomicsListProvider(farm), (_, _) {});
        await _read(container, farm);
        container.listen(animalesProvider(farm), (_, _) {});
        container.listen(bajasAnimalesProvider(farm), (_, _) {});
        container.listen(conteosGruposProvider(farm), (_, _) {});
        container.listen(
          economicsV2CycleMembersProvider(farm, 'current-cycle'),
          (_, _) {},
        );
        await _readInventory(container, farm);
      }
      await container.read(financeExpenseMutationProvider(groupFarmId).future);
      final draft = FinanceExpenseDraft(
        targetKind: FinanceExpenseTargetKind.groupPeriod,
        targetId: openPeriodId,
        farmId: groupFarmId,
        operationId: 'operation',
        occurredOn: DateTime(2026, 9),
        amount: 10,
        category: 'Health',
      );
      await container
          .read(financeExpenseMutationProvider(groupFarmId).notifier)
          .create(draft);
      await _read(container, groupFarmId);
      await container.read(groupMeatMutationProvider(groupFarmId).future);
      final request = GroupFeedOperation.create(
        period: groupPage().items.single,
        input: MixtureInput(
          mixtureId: closedPeriodId,
          farmId: groupFarmId,
          groupId: groupId,
          startDate: DateTime(2026, 9),
          ingredients: const [
            MixtureIngredientInput(
              categoryId: groupSnapshotId,
              quantityKg: 1,
              totalCost: 2,
            ),
          ],
        ),
      );
      await container
          .read(groupMeatMutationProvider(groupFarmId).notifier)
          .writeFeed(request);
      await _read(container, groupFarmId);
      await container
          .read(groupMeatMutationProvider(groupFarmId).notifier)
          .sell(
            GroupMeatSale(
              period: groupPage().items.single,
              animals: [saleAnimal],
              soldOn: DateTime(2026, 12, 8),
              kg: '2.50',
              amount: '0',
              reasonId: groupSnapshotId,
            ),
            cycleId: 'current-cycle',
          );
      await _read(container, groupFarmId);
      await _readInventory(container, groupFarmId);
      final closed = container
          .read(groupEconomicsListProvider(groupFarmId))
          .requireValue
          .page
          .items
          .single;
      expect(closed.periodId, openPeriodId);
      expect(closed.source, GroupMetricsSource.snapshot);
      expect(closed.closedOn, isNotNull);
      expect(cycles.reads, {groupFarmId: 2, otherGroupFarmId: 1});
      for (final counts in [
        inventory.animals,
        inventory.bajas,
        inventory.counts,
      ]) {
        expect(counts, {groupFarmId: 2, otherGroupFarmId: 1});
      }
      for (final counts in [
        finances.expenses,
        finances.balance,
        food.reads,
        groups.reads,
      ]) {
        expect(counts, {groupFarmId: 4, otherGroupFarmId: 1});
      }
      await container.read(groupMeatMutationProvider(otherGroupFarmId).future);
      await expectLater(
        container
            .read(groupMeatMutationProvider(otherGroupFarmId).notifier)
            .writeFeed(request),
        throwsArgumentError,
      );
      expect(native.writes, 1);
    },
  );

  test(
    'uncertain extra delete retains operation and source clock even after another read',
    () async {
      final repository = _Finances()..failDelete = true;
      final container = ProviderContainer.test(
        overrides: [financesRepositoryProvider.overrideWithValue(repository)],
      );
      container.listen(financeExpenseMutationProvider(groupFarmId), (_, _) {});
      await container.read(financeExpenseMutationProvider(groupFarmId).future);
      final notifier = container.read(
        financeExpenseMutationProvider(groupFarmId).notifier,
      );
      final first = _expense('first-operation', 10);
      final refreshed = _expense('new-operation', 11);
      await expectLater(
        notifier.delete(first),
        throwsA(isA<PostgrestException>()),
      );
      await notifier.delete(refreshed);
      expect(repository.deleted, [same(first), same(first)]);
      await notifier.delete(refreshed);
      expect(repository.deleted.last, same(refreshed));
    },
  );
}

Future<void> _read(ProviderContainer container, String farm) async {
  await container.read(financeExpensesProvider(farm).future);
  await container.read(breakEvenPointsProvider(farm).future);
  await container.read(foodMixturesProvider(farm).future);
  await container.read(groupEconomicsListProvider(farm).future);
}

Future<void> _readInventory(ProviderContainer container, String farm) async {
  await container.read(animalesProvider(farm).future);
  await container.read(bajasAnimalesProvider(farm).future);
  await container.read(conteosGruposProvider(farm).future);
  await container.read(
    economicsV2CycleMembersProvider(farm, 'current-cycle').future,
  );
}

class _Inventory extends Fake implements AnimalesRepository {
  final animals = <String, int>{};
  final bajas = <String, int>{};
  final counts = <String, int>{};
  @override
  Future<List<Animal>> getAnimales(String farm) async {
    animals.update(farm, (n) => n + 1, ifAbsent: () => 1);
    return [];
  }

  @override
  Future<List<BajaAnimal>> getBajasAnimales(String farm) async {
    bajas.update(farm, (n) => n + 1, ifAbsent: () => 1);
    return [];
  }

  @override
  Future<Map<String, ConteoGrupo>> getConteosGrupos(String farm) async {
    counts.update(farm, (n) => n + 1, ifAbsent: () => 1);
    return {};
  }
}

class _Cycles extends Fake implements EconomicsV2Repository {
  final reads = <String, int>{};
  @override
  Future<EconomicsV2CycleMembers> getCycleMembers({
    required String farmId,
    required String cycleId,
  }) async {
    reads.update(farmId, (n) => n + 1, ifAbsent: () => 1);
    return EconomicsV2CycleMembers(members: [], candidates: []);
  }
}

FinanceExpense _expense(String operation, int hour) => FinanceExpense(
  id: 'expense',
  targetKind: FinanceExpenseTargetKind.groupPeriod,
  targetId: openPeriodId,
  targetLabel: 'North',
  occurredOn: DateTime(2026, 9),
  amount: 1,
  category: 'Health',
  note: null,
  createdAt: DateTime.utc(2026, 9),
  updatedAt: DateTime.utc(2026, 9, 1, hour),
  canMutate: true,
  farmId: groupFarmId,
  operationId: operation,
);

class _Finances extends Fake implements FinancesRepository {
  final expenses = <String, int>{};
  final balance = <String, int>{};
  final deleted = <FinanceExpense>[];
  bool failDelete = false;
  @override
  Future<FinanceExpensesSnapshot> getExpenses(String farmId) async {
    expenses.update(farmId, (count) => count + 1, ifAbsent: () => 1);
    return FinanceExpensesSnapshot(
      farmId: farmId,
      role: 'editor',
      canEdit: true,
      targets: const [],
      expenses: const [],
    );
  }

  @override
  Future<List<BreakEvenPoint>> getBreakEvenPoints(String farmId) async {
    balance.update(farmId, (count) => count + 1, ifAbsent: () => 1);
    return [];
  }

  @override
  Future<void> createExpense(String farmId, FinanceExpenseDraft draft) async {}
  @override
  Future<void> deleteExpense(String farmId, FinanceExpense expense) async {
    deleted.add(expense);
    if (failDelete) {
      failDelete = false;
      throw const PostgrestException(
        message: 'Uncertain response',
        code: '503',
      );
    }
  }
}

class _Food extends Fake implements ComidaRepository {
  final reads = <String, int>{};
  @override
  Future<List<FoodMixture>> getMixtures(String farmId) async {
    reads.update(farmId, (count) => count + 1, ifAbsent: () => 1);
    return [];
  }
}

class _Groups extends Fake implements GroupEconomicsRepository {
  final reads = <String, int>{};
  bool closed = false;
  @override
  Future<GroupEconomicsPage> fetchPage(
    String farmId, {
    GroupEconomicsCursor? cursor,
  }) async {
    reads.update(farmId, (count) => count + 1, ifAbsent: () => 1);
    return GroupEconomicsDecoder.decode(
      groupPageJson(
        items: [
          {
            ...groupPeriodJson(closed: closed, farmId: farmId),
            'period_id': openPeriodId,
            'stable_key': 'group-period:$openPeriodId',
          },
        ],
      ),
      farmId,
      pageSize: 25,
    );
  }
}

class _Native extends Fake implements GroupMeatRepository {
  void Function()? onSale;
  @override
  Future<GroupMeatSaleReceipt> sell(GroupMeatSale request) async {
    onSale?.call();
    return GroupMeatSaleReceipt.decode(
      saleReceiptJson(request, closed: true),
      request,
    );
  }

  int writes = 0;
  @override
  Future<void> writeFeed(GroupFeedOperation request) async {
    writes++;
  }
}
