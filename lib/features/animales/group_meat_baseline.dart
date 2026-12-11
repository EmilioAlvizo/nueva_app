import '../comida/comida_models.dart' show newFoodUuid;
import 'group_meat_admission.dart';

final class GroupMeatBaselineAnimal {
  const GroupMeatBaselineAnimal({
    required this.id,
    required this.farmId,
    required this.groupId,
    required this.purposeId,
    required this.bracelet,
    required this.knownCost,
  });
  final String id;
  final String farmId;
  final String groupId;
  final String purposeId;
  final int? bracelet;
  final String? knownCost;
}

final class GroupMeatBaseline {
  GroupMeatBaseline._(this.farmId, this.groupId, this.costs)
    : operationId = newFoodUuid();

  factory GroupMeatBaseline.create({
    required String farmId,
    required String groupId,
    required String purposeId,
    required List<GroupMeatBaselineAnimal> animals,
    required Map<String, String> missingCosts,
  }) {
    final ids = <String>{};
    if (animals.isEmpty ||
        animals.any(
          (animal) =>
              animal.farmId != farmId ||
              animal.groupId != groupId ||
              animal.purposeId != purposeId ||
              !ids.add(animal.id),
        )) {
      throw ArgumentError(
        'Baseline requires the complete active same-scope population',
      );
    }
    if (missingCosts.keys.any(
      (id) =>
          !animals.any((animal) => animal.id == id && animal.knownCost == null),
    )) {
      throw ArgumentError('Known acquisition costs cannot be overwritten');
    }
    final costs = <Map<String, String>>[];
    for (final animal in animals) {
      final cost = animal.knownCost ?? missingCosts[animal.id];
      if (cost == null) {
        throw ArgumentError('Unknown acquisition cost requires explicit input');
      }
      costs.add(
        Map.unmodifiable({
          'animal_id': animal.id,
          'costo_adquisicion': AcquisitionCost(cost).text,
        }),
      );
    }
    return GroupMeatBaseline._(farmId, groupId, List.unmodifiable(costs));
  }

  final String farmId;
  final String groupId;
  final String operationId;
  final List<Map<String, String>> costs;
  Map<String, dynamic> toRpcParams() => {
    'p_granja_id': farmId,
    'p_operation_id': operationId,
    'p_grupo_id': groupId,
    'p_costos': costs,
  };
}

final class GroupMeatBaselineReceipt {
  const GroupMeatBaselineReceipt({
    required this.periodId,
    required this.effectiveAt,
    required this.replayed,
  });
  final String periodId;
  final DateTime effectiveAt;
  final bool replayed;
}
