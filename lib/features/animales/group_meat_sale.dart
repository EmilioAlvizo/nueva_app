import '../comida/comida_models.dart' show newFoodUuid;
import '../finanzas/domain/entities/group_economics.dart';
import '../model/animal/animal.dart';
import 'group_meat_admission.dart';

/// Resolves only selected, physically active animals against a complete public read.
/// A closed period alone does not prove that an active legacy animal was captured.
GroupEconomicsPeriod? nativeSalePeriod(
  String farmId,
  List<Animal> animals,
  List<GroupEconomicsPeriod> periods,
) {
  if (animals.isEmpty ||
      animals.any(
        (a) => a.granjaId != farmId || !a.activo || a.bajaId != null,
      )) {
    throw ArgumentError('Invalid physical sale selection');
  }
  if (periods.any((p) => p.farmId != farmId)) {
    throw ArgumentError('Foreign period scope');
  }
  final matches = periods
      .where(
        (p) =>
            p.source == GroupMetricsSource.live &&
            p.closedOn == null &&
            animals.any(
              (a) => a.grupoId == p.groupId && a.propositoId == p.purposeId,
            ),
      )
      .toList();
  if (matches.isEmpty) return null;
  if (matches.length != 1 ||
      animals.any(
        (a) =>
            a.grupoId != matches.single.groupId ||
            a.propositoId != matches.single.purposeId,
      )) {
    throw ArgumentError('Select one physical group and purpose');
  }
  return matches.single;
}

/// Retained by the form until the outcome is known, including a lost closing receipt.
final class GroupMeatSale {
  GroupMeatSale({
    required GroupEconomicsPeriod period,
    required List<Animal> animals,
    required DateTime soldOn,
    required String kg,
    required String amount,
    required String reasonId,
    String? notes,
  }) : farmId = period.farmId,
       periodId = period.periodId,
       groupId = period.groupId,
       purposeId = period.purposeId,
       typeId = animals.isEmpty ? '' : animals.first.tipoAnimalId,
       operationId = newFoodUuid(),
       animalIds = List.unmodifiable(animals.map((a) => a.id).toList()..sort()),
       params = Map.unmodifiable({
         'p_granja_id': period.farmId,
         'p_period_id': period.periodId,
         'p_animal_ids': List.unmodifiable(
           animals.map((a) => a.id).toList()..sort(),
         ),
         'p_sold_on': groupMeatDate(soldOn),
         'p_saleable_kg': AcquisitionCost(kg).text,
         'p_total_amount': AcquisitionCost(amount).text,
         'p_razon_baja_id': reasonId,
         'p_notes': notes,
       }) {
    if (nativeSalePeriod(farmId, animals, [period]) != period ||
        animalIds.toSet().length != animalIds.length ||
        AcquisitionCost(kg).atScale(AcquisitionCost(kg).scale) == BigInt.zero ||
        reasonId.isEmpty) {
      throw ArgumentError('Invalid native sale');
    }
  }
  final String farmId;
  final String periodId;
  final String groupId;
  final String purposeId;
  final String typeId;
  final String operationId;
  final List<String> animalIds;
  final Map<String, dynamic> params;
  Map<String, dynamic> toRpcParams() => {
    ...params,
    'p_operation_id': operationId,
  };
}

final class GroupMeatSaleReceipt {
  GroupMeatSaleReceipt._(
    this.saleId,
    this.bajaId,
    this.periodId,
    this.sourceStatus,
    this.snapshotId,
    this.receiptVersion,
    this.replayed,
    this.source,
  );
  factory GroupMeatSaleReceipt.decode(Object? raw, GroupMeatSale request) {
    if (raw is! Map) throw const FormatException('Invalid sale receipt');
    final closed = raw['source_status'] == 'closed';
    final batch = request.animalIds.length > 1;
    final version = batch
        ? (closed
              ? 'group-meat-sale-batch-closing.v1'
              : 'group-meat-sale-batch.v1')
        : (closed
              ? 'group-meat-sale-individual-closing.v1'
              : 'group-meat-sale-individual.v1');
    final ids = batch ? raw['animal_ids'] : [raw['animal_id']];
    final dispositions = batch ? raw['dispositions'] : [raw['disposition']];
    if (raw['contract_version'] != 'group-economics.forward.v3' ||
        raw['receipt_version'] != version ||
        raw['operation_id'] != request.operationId ||
        raw['period_id'] != request.periodId ||
        raw['group_id'] != request.groupId ||
        raw['sold_on'] != request.params['p_sold_on'] ||
        raw['quantity'] != request.animalIds.length ||
        raw['record_kind'] != (batch ? 'group' : 'individual') ||
        raw['replayed'] is! bool ||
        !['open', 'closed'].contains(raw['source_status']) ||
        ids is! List ||
        ids.length != request.animalIds.length ||
        ids.toSet().length != ids.length ||
        !ids.toSet().containsAll(request.animalIds) ||
        dispositions is! List ||
        dispositions.length != ids.length ||
        dispositions
                .whereType<Map>()
                .map((d) => d['animal_id'])
                .toSet()
                .length !=
            ids.length ||
        dispositions.any((d) => d is! Map || !ids.contains(d['animal_id'])) ||
        raw['event_position'] is! int ||
        raw['source_digest'] is! String ||
        (raw['source_digest'] as String).isEmpty ||
        (!closed && raw['snapshot_id'] != null)) {
      throw const FormatException('Native sale receipt scope differs');
    }
    return GroupMeatSaleReceipt._(
      _id(raw['sale_id']),
      _id(raw['baja_id']),
      request.periodId,
      raw['source_status'] as String,
      closed ? _id(raw['snapshot_id']) : null,
      version,
      raw['replayed'] as bool,
      Map<String, dynamic>.unmodifiable(raw),
    );
  }
  final String saleId;
  final String bajaId;
  final String periodId;
  final String sourceStatus;
  final String? snapshotId;
  final String receiptVersion;
  final bool replayed;

  /// Actual public receipt, including server dispositions and branch-specific IDs.
  final Map<String, dynamic> source;
  static String _id(Object? value) {
    if (value is! String ||
        !RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        ).hasMatch(value)) {
      throw const FormatException('Invalid sale identity');
    }
    return value;
  }
}
