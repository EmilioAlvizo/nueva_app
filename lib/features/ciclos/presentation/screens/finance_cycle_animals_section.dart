import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/primitive_formatting_extensions.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../animales/animales_provider.dart';
import '../../../animales/group_meat_providers.dart';
import '../../../animales/group_meat_sale.dart';
import '../../../animales/animal_mutation_error.dart';
import '../../../animales/registrar_baja_sheet.dart';
import '../../../finanzas/domain/entities/group_economics.dart';
import '../../../model/animal/animal.dart';
import '../../../../core/testing/app_widget_keys.dart';
import '../../domain/economics_v2_models.dart';
import '../providers/cycle_providers.dart';
import '../widgets/finance_cycle_animals_views.dart';

class FinanceCycleAnimalsSection extends ConsumerStatefulWidget {
  const FinanceCycleAnimalsSection({
    required this.farmId,
    required this.cycleId,
    required this.detail,
    required this.members,
    required this.canAssign,
    required this.isPending,
    this.now,
    super.key,
  });

  final String farmId;
  final String cycleId;
  final EconomicsV2CycleDetail detail;
  final EconomicsV2CycleMembers members;
  final bool canAssign;
  final bool isPending;
  final DateTime Function()? now;

  @override
  ConsumerState<FinanceCycleAnimalsSection> createState() =>
      _FinanceCycleAnimalsSectionState();
}

class _FinanceCycleAnimalsSectionState
    extends ConsumerState<FinanceCycleAnimalsSection> {
  List<Animal>? _physicalInventory;
  bool _openingSale = false;
  String get farmId => widget.farmId;
  String get cycleId => widget.cycleId;
  EconomicsV2CycleDetail get detail => widget.detail;
  EconomicsV2CycleMembers get members => widget.members;
  bool get canAssign => widget.canAssign;
  bool get isPending => widget.isPending;
  DateTime Function()? get now => widget.now;

  @override
  void didUpdateWidget(covariant FinanceCycleAnimalsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.farmId != farmId || oldWidget.cycleId != cycleId) {
      _physicalInventory = null;
      _openingSale = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final workflow = ref.watch(financeCyclesWorkflowProvider(farmId));
    final notifier = ref.read(financeCyclesWorkflowProvider(farmId).notifier);
    final todayValue = now?.call() ?? DateTime.now();
    final today = DateUtils.dateOnly(todayValue);
    final cycleStart = DateUtils.dateOnly(detail.startsOn);
    final canStartAssignment = !today.isBefore(cycleStart);
    final activeCount = detail.activeAnimalCount;
    final exitedCount = detail.exitedAnimalCount;
    final candidatesById = {
      for (final candidate in members.candidates) candidate.animalId: candidate,
    };
    final activeMembers = [
      for (final member in members.members)
        if (member.isActive &&
            (_physicalInventory == null ||
                _physicalInventory!.any(
                  (a) =>
                      a.id == member.animalId &&
                      a.granjaId == farmId &&
                      a.activo &&
                      a.bajaId == null,
                )))
          member,
    ];
    final selectableIds =
        workflow.animalsStep == FinanceCycleAnimalsStep.saleSelection
        ? {for (final member in activeMembers) member.animalId}
        : candidatesById.keys.toSet();
    final selectedIds = Set<String>.unmodifiable(
      workflow.selectedAnimalIds.where(selectableIds.contains),
    );
    final selectedCandidates = [
      for (final animalId in selectedIds) ?candidatesById[animalId],
    ];

    ref.listen(economicsV2CycleMembersProvider(farmId, cycleId), (_, next) {
      final latest = next.value;
      if (latest == null) return;
      final latestWorkflow = ref.read(financeCyclesWorkflowProvider(farmId));
      final availableIds =
          latestWorkflow.animalsStep == FinanceCycleAnimalsStep.saleSelection
          ? {
              for (final member in latest.members)
                if (member.isActive) member.animalId,
            }
          : {for (final candidate in latest.candidates) candidate.animalId};
      final selection = latestWorkflow.selectedAnimalIds;
      if (selection.any((animalId) => !availableIds.contains(animalId))) {
        ref
            .read(financeCyclesWorkflowProvider(farmId).notifier)
            .resetAnimalAssignment();
      }
    });

    final body = switch ((workflow.animalsStep, workflow.joinedOn)) {
      (FinanceCycleAnimalsStep.members, _) => FinanceCycleAnimalsMembersView(
        members: members.members,
        activeCount: activeCount,
        exitedCount: exitedCount,
        canAssign: canAssign,
        canStartAssignment: canStartAssignment,
        onAdd: notifier.startAnimalSelection,
        canSell:
            canAssign &&
            detail.purpose == EconomicsV2Purpose.carne &&
            activeMembers.isNotEmpty &&
            !_openingSale,
        onSell: () => unawaited(_startSale(context, ref)),
      ),
      (FinanceCycleAnimalsStep.selection, _) => FinanceCycleAnimalSelectionView(
        candidates: [
          for (final candidate in members.candidates)
            if (_matchesCandidate(candidate, workflow)) candidate,
        ],
        selectedAnimalIds: selectedIds,
        query: workflow.animalSearchQuery,
        filter: workflow.animalFilter,
        hasGroupedCandidates: members.candidates.any(_isGrouped),
        hasUngroupedCandidates: members.candidates.any(
          (candidate) => !_isGrouped(candidate),
        ),
        onQueryChanged: notifier.setAnimalSearchQuery,
        onFilterChanged: notifier.setAnimalFilter,
        onToggleAnimal: notifier.toggleAnimal,
        onClear: notifier.clearSelectedAnimals,
        onContinue: () => notifier.continueAnimalSelection(today),
      ),
      (FinanceCycleAnimalsStep.confirmation, final joinedOn?) =>
        FinanceCycleAnimalConfirmationView(
          candidates: selectedCandidates,
          joinedOn: joinedOn,
          projectedActiveCount: activeCount + selectedCandidates.length,
          isPending: isPending,
          onSelectDate: () => unawaited(
            _selectJoinedOn(
              context,
              ref,
              initialDate: joinedOn,
              firstDate: cycleStart,
              lastDate: today,
            ),
          ),
          onCancel: notifier.backAnimalAssignment,
          onConfirm: () => unawaited(
            ref
                .read(
                  financeCycleWorkspaceMutationsProvider(
                    farmId,
                    cycleId,
                  ).notifier,
                )
                .assignAnimals(
                  animalIds: workflow.selectedAnimalIds,
                  joinedOn: joinedOn,
                ),
          ),
        ),
      (FinanceCycleAnimalsStep.confirmation, null) =>
        FinanceCycleAnimalsMembersView(
          members: members.members,
          activeCount: activeCount,
          exitedCount: exitedCount,
          canAssign: canAssign,
          canStartAssignment: canStartAssignment,
          onAdd: notifier.startAnimalSelection,
          canSell:
              canAssign &&
              detail.purpose == EconomicsV2Purpose.carne &&
              activeMembers.isNotEmpty &&
              !_openingSale,
          onSell: () => unawaited(_startSale(context, ref)),
        ),
      (FinanceCycleAnimalsStep.saleSelection, _) =>
        FinanceCycleMeatSaleSelectionView(
          members: activeMembers,
          selectedAnimalIds: selectedIds,
          onToggleAnimal: notifier.toggleAnimal,
          onSelectAll: () => notifier.selectAllAnimals(
            activeMembers.map((member) => member.animalId),
          ),
          onClear: notifier.clearSelectedAnimals,
          onCancel: notifier.resetAnimalAssignment,
          onContinue: () => unawaited(
            _recordSale(
              context,
              ref,
              selectedAnimalIds: selectedIds.toList(growable: false),
              soldOn: today,
            ),
          ),
        ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        body,
        if (canAssign && detail.purpose == EconomicsV2Purpose.carne) ...[
          Text(context.l10n.groupMeatSalePhysical),
          FilledButton.icon(
            key: const ValueKey(AppWidgetKeys.cyclePhysicalSale),
            onPressed: _openingSale
                ? null
                : () => unawaited(_openPhysicalSale(context, ref)),
            icon: const Icon(Icons.sell_outlined),
            label: Text(context.l10n.groupMeatSaleCurrentAction),
          ),
        ],
      ],
    );
  }

  bool _matchesCandidate(
    EconomicsV2AnimalCandidate candidate,
    FinanceCyclesWorkflowState workflow,
  ) {
    final grouped = _isGrouped(candidate);
    final matchesFilter = switch (workflow.animalFilter) {
      FinanceCycleAnimalFilter.all => true,
      FinanceCycleAnimalFilter.grouped => grouped,
      FinanceCycleAnimalFilter.ungrouped => !grouped,
    };
    if (!matchesFilter) return false;
    final query = workflow.animalSearchQuery.normalizedForSearch();
    if (query.isEmpty) return true;
    final searchable = '${candidate.label} ${candidate.groupName ?? ''}'
        .normalizedForSearch();
    return searchable.contains(query);
  }

  bool _isGrouped(EconomicsV2AnimalCandidate candidate) =>
      candidate.groupName?.trim().isNotEmpty ?? false;

  Future<void> _startSale(BuildContext context, WidgetRef ref) async {
    if (_openingSale) return;
    final actionFarm = farmId;
    final actionCycle = cycleId;
    setState(() => _openingSale = true);
    try {
      final inventory = await ref
          .read(animalesRepositoryProvider)
          .getAnimales(farmId);
      if (!context.mounted || farmId != actionFarm || cycleId != actionCycle) {
        return;
      }
      setState(() => _physicalInventory = inventory);
      ref
          .read(financeCyclesWorkflowProvider(farmId).notifier)
          .startSaleSelection();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(animalMutationError(error, context.l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _openingSale = false);
    }
  }

  Future<void> _openPhysicalSale(BuildContext context, WidgetRef ref) async {
    if (_openingSale) return;
    final actionFarm = farmId;
    final actionCycle = cycleId;
    setState(() => _openingSale = true);
    try {
      final periods = await ref
          .read(groupMeatRepositoryProvider)
          .periods(farmId);
      if (!context.mounted || farmId != actionFarm || cycleId != actionCycle) {
        return;
      }
      if (periods.any((p) => p.farmId != farmId)) {
        throw ArgumentError('Foreign sale scope');
      }
      if (periods.any(
        (p) => p.source == GroupMetricsSource.live && p.closedOn == null,
      )) {
        await _physicalSale(context, periods);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.financePhysicalNoActiveMeat)),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(animalMutationError(error, context.l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _openingSale = false);
    }
  }

  Future<void> _physicalSale(
    BuildContext context,
    List<GroupEconomicsPeriod> periods, {
    List<String> animalIds = const [],
    String? typeId,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    routeSettings: const RouteSettings(name: 'cycle-physical-meat-sale'),
    builder: (_) => RegistrarBajaSheet(
      granjaId: farmId,
      isDark: Theme.of(context).brightness == Brightness.dark,
      nativePeriods: periods,
      initialAnimalIds: animalIds,
      tipoAnimalIdInicial: typeId,
      cycleId: cycleId,
      saleOnly: true,
      requireNativePeriod: true,
    ),
  );

  Future<void> _selectJoinedOn(
    BuildContext context,
    WidgetRef ref, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      routeSettings: const RouteSettings(name: 'cycle-animal-joined-on'),
    );
    if (!context.mounted || selected == null) return;
    ref
        .read(financeCyclesWorkflowProvider(farmId).notifier)
        .setAnimalJoinedOn(selected);
  }

  Future<void> _recordSale(
    BuildContext context,
    WidgetRef ref, {
    required List<String> selectedAnimalIds,
    required DateTime soldOn,
  }) async {
    final actionFarm = farmId;
    final actionCycle = cycleId;
    try {
      final periods = await ref
          .read(groupMeatRepositoryProvider)
          .periods(farmId);
      if (!context.mounted || farmId != actionFarm || cycleId != actionCycle) {
        return;
      }
      final inventory = await ref
          .read(animalesRepositoryProvider)
          .getAnimales(farmId);
      if (!context.mounted || farmId != actionFarm || cycleId != actionCycle) {
        return;
      }
      final selected = inventory
          .where((a) => selectedAnimalIds.contains(a.id))
          .toList();
      if (selected.length != selectedAnimalIds.length) {
        throw ArgumentError('Sale selection changed');
      }
      final period = nativeSalePeriod(farmId, selected, periods);
      if (period != null) {
        await _physicalSale(
          context,
          periods,
          animalIds: selectedAnimalIds,
          typeId: selected.first.tipoAnimalId,
        );
        return;
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(animalMutationError(error, context.l10n))),
        );
      }
      return;
    }
    final draft = await showFinanceCycleSaleDialog(
      context,
      selectedCount: selectedAnimalIds.length,
    );
    if (draft == null ||
        !context.mounted ||
        farmId != actionFarm ||
        cycleId != actionCycle) {
      return;
    }
    await ref
        .read(financeCycleWorkspaceMutationsProvider(farmId, cycleId).notifier)
        .recordCycleAnimalSale(
          animalIds: selectedAnimalIds,
          soldOn: soldOn,
          totalAmount: draft.totalAmount,
          totalWeightKg: draft.totalWeightKg,
          note: draft.note,
        );
  }
}
