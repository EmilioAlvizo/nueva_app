import '../comida/comida_models.dart' show newFoodUuid;

final class GroupMeatBaselineRequired implements Exception {
  const GroupMeatBaselineRequired();
}

/// Exact input representation. Display rounding must never normalize a write.
final class AcquisitionCost {
  AcquisitionCost(String value) : text = value.trim() {
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) {
      throw ArgumentError.value(
        value,
        'cost',
        'Expected a nonnegative decimal',
      );
    }
  }

  final String text;
  int get scale => text.contains('.') ? text.length - text.indexOf('.') - 1 : 0;
  BigInt atScale(int scale) =>
      BigInt.parse(text.replaceAll('.', '')) *
      BigInt.from(10).pow(scale - this.scale);
  bool get isCentAmount =>
      scale <= 2 ||
      atScale(scale) % BigInt.from(10).pow(scale - 2) == BigInt.zero;

  static bool sumMatches(
    Iterable<AcquisitionCost> costs,
    AcquisitionCost total,
  ) {
    final values = costs.toList();
    final scale = values.fold(
      total.scale,
      (largest, cost) => cost.scale > largest ? cost.scale : largest,
    );
    return values.fold(BigInt.zero, (sum, cost) => sum + cost.atScale(scale)) ==
        total.atScale(scale);
  }
}

/// One logical submit owns its operation and ordered child IDs, including retries.
final class GroupMeatAdmission {
  GroupMeatAdmission._({
    required this.farmId,
    required this.operationId,
    required this.groupId,
    required this.typeId,
    required this.acquisitionTypeId,
    required this.acquiredOn,
    required this.animals,
    required this.totalCost,
    required this.supplier,
    required this.notes,
  });

  factory GroupMeatAdmission.create({
    required String farmId,
    required String groupId,
    required String typeId,
    required String purposeId,
    required String acquisitionTypeId,
    required DateTime acquiredOn,
    required int quantity,
    List<String?>? individualCosts,
    String? totalCost,
    List<int> bracelets = const [],
    String? supplier,
    String? notes,
  }) {
    if (quantity < 1 ||
        bracelets.length > quantity ||
        bracelets.toSet().length != bracelets.length ||
        bracelets.any((value) => value < 1 || value > 32767)) {
      throw ArgumentError('Invalid admission quantity or bracelets');
    }
    if ([
      farmId,
      groupId,
      typeId,
      purposeId,
      acquisitionTypeId,
    ].any((id) => id.trim().isEmpty)) {
      throw ArgumentError('Missing admission identity');
    }
    final total = totalCost == null ? null : AcquisitionCost(totalCost);
    final costs = individualCosts
        ?.map((cost) => cost == null ? null : AcquisitionCost(cost))
        .toList();
    if (costs != null &&
        (costs.length != quantity || costs.any((cost) => cost == null))) {
      throw ArgumentError('Individual acquisition costs must be complete');
    }
    if (costs == null && (total == null || !total.isCentAmount)) {
      throw ArgumentError(
        'Total-only acquisition requires an explicit cent-domain amount',
      );
    }
    if (costs != null &&
        total != null &&
        !AcquisitionCost.sumMatches(
          costs.whereType<AcquisitionCost>(),
          total,
        )) {
      throw ArgumentError('Total does not equal individual acquisition costs');
    }
    return GroupMeatAdmission._(
      farmId: farmId,
      operationId: newFoodUuid(),
      groupId: groupId,
      typeId: typeId,
      acquisitionTypeId: acquisitionTypeId,
      acquiredOn: acquiredOn,
      animals: List.unmodifiable([
        for (var index = 0; index < quantity; index++)
          Map<String, Object>.unmodifiable({
            'animal_id': newFoodUuid(),
            'proposito_id': purposeId,
            if (costs != null) 'costo_adquisicion': costs[index]!.text,
            if (index < bracelets.length) 'brazalete': bracelets[index],
            'notas': ?notes,
          }),
      ]),
      totalCost: total?.text,
      supplier: supplier,
      notes: notes,
    );
  }

  final String farmId;
  final String operationId;
  final String groupId;
  final String typeId;
  final String acquisitionTypeId;
  final DateTime acquiredOn;
  final List<Map<String, Object>> animals;
  final String? totalCost;
  final String? supplier;
  final String? notes;

  Map<String, dynamic> toRpcParams() => {
    'p_granja_id': farmId,
    'p_operation_id': operationId,
    'p_grupo_id': groupId,
    'p_tipo_animal_id': typeId,
    'p_tipo_adquisicion_id': acquisitionTypeId,
    'p_fecha_adquisicion': groupMeatDate(acquiredOn),
    'p_animales': animals,
    'p_costo_total': totalCost,
    'p_proveedor': supplier,
    'p_notas': notes,
  };
}

String groupMeatDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

final class GroupMeatAdmissionReceipt {
  const GroupMeatAdmissionReceipt({
    required this.altaId,
    required this.periodId,
    required this.effectiveOn,
    required this.replayed,
  });
  final String altaId;
  final String periodId;
  final DateTime effectiveOn;
  final bool replayed;
}
