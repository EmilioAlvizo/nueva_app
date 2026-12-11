import '../finanzas/domain/entities/group_economics.dart';
import 'comida_models.dart';

/// The assignment clock is a concurrency token, never the public header clock.
final class GroupFeedEditContext {
  GroupFeedEditContext._(
    this.farmId,
    this.groupId,
    this.periodId,
    this.canEdit,
    this.isOpen,
    this.assignmentUpdatedAt,
    this.source,
    this.components,
  );

  factory GroupFeedEditContext.decode(
    Map json,
    String farmId,
    String mixtureId,
  ) {
    final source = Map<String, dynamic>.from(json['mixture'] as Map);
    final assignment = json['assignment'] as Map;
    final groupId = json['group_id'] as String;
    final periodId = assignment['period_id'] as String;
    final token = assignment['updated_at'] as String;
    if (json['contract_version'] != 'group-feed-edit-context.v1' ||
        json['source_kind'] != 'farmGroup' ||
        json['granja_id'] != farmId ||
        source['id'] != mixtureId ||
        source['granja_id'] != farmId ||
        source['grupo_id'] != groupId ||
        (source['group_meat_period_id'] != null &&
            source['group_meat_period_id'] != periodId) ||
        !['open', 'closed'].contains(assignment['status']) ||
        DateTime.tryParse(token) == null) {
      throw const FormatException('Invalid native food context');
    }
    final components =
        <
          ({
            String id,
            String foodId,
            String categoryId,
            double kg,
            double cost,
          })
        >[];
    for (final raw in json['components'] as List) {
      final component = raw['component'] as Map;
      final food = raw['food'] as Map;
      final kg = (component['cantidad'] as num).toDouble();
      final cost = (food['precio'] as num).toDouble();
      if (component['mezcla_id'] != mixtureId ||
          component['granja_id'] != farmId ||
          food['granja_id'] != farmId ||
          component['comida_id'] != food['id'] ||
          !kg.isFinite ||
          kg <= 0 ||
          !cost.isFinite ||
          cost < 0) {
        throw const FormatException('Invalid native food component');
      }
      components.add((
        id: component['id'] as String,
        foodId: food['id'] as String,
        categoryId: food['cat_comida_id'] as String,
        kg: kg,
        cost: cost,
      ));
    }
    if (components.isEmpty) {
      throw const FormatException('Missing native food components');
    }
    return GroupFeedEditContext._(
      farmId,
      groupId,
      periodId,
      json['can_edit'] as bool,
      assignment['status'] == 'open',
      token,
      Map.unmodifiable(source),
      List.unmodifiable(components),
    );
  }

  final String farmId;
  final String groupId;
  final String periodId;
  final bool canEdit;
  final bool isOpen;
  final String assignmentUpdatedAt;
  final Map<String, dynamic> source;
  final List<
    ({String id, String foodId, String categoryId, double kg, double cost})
  >
  components;
  String get mixtureId => source['id'] as String;
  DateTime get headerUpdatedAt =>
      DateTime.parse(source['updated_at'] as String);

  FoodMixture toMixture(FoodMixture previous, List<FoodCategory> categories) {
    if (previous.id != mixtureId || previous.farmId != farmId) {
      throw const FormatException('Food context source differs');
    }
    final labels = {
      for (final line in previous.ingredients)
        line.categoryId: (line.categoryName, line.categoryIsActive),
      for (final category in categories)
        category.id: (category.name, category.isActive),
    };
    return FoodMixture(
      id: mixtureId,
      farmId: farmId,
      groupId: groupId,
      groupName: previous.groupName,
      startDate: DateTime.parse(source['fecha_inicio'] as String),
      endDate: source['fecha_termino'] == null
          ? null
          : DateTime.parse(source['fecha_termino'] as String),
      updatedAt: headerUpdatedAt,
      groupMeatPeriodId: source['group_meat_period_id'] as String?,
      meatExempt: true,
      ingredients: [
        for (final line in components)
          MixtureIngredient(
            id: line.id,
            foodId: line.foodId,
            categoryId: line.categoryId,
            categoryName: labels[line.categoryId]!.$1,
            categoryIsActive: labels[line.categoryId]!.$2,
            quantityKg: line.kg,
            totalCost: line.cost,
          ),
      ],
    );
  }
}

final class GroupFeedOperation {
  GroupFeedOperation._(this.farmId, this.rpc, Map<String, dynamic> params)
    : params = Map.unmodifiable(params);

  factory GroupFeedOperation.create({
    required GroupEconomicsPeriod period,
    required MixtureInput input,
  }) {
    if (period.source != GroupMetricsSource.live) {
      throw StateError('Closed food period');
    }
    if (period.farmId != input.farmId || period.groupId != input.groupId) {
      throw ArgumentError('Food target scope differs');
    }
    return GroupFeedOperation._(input.farmId, 'crear_mezcla_grupo_v1', {
      ..._input(input),
      'p_operation_id': newFoodUuid(),
      'p_period_id': period.periodId,
    });
  }

  factory GroupFeedOperation.update({
    required GroupFeedEditContext context,
    required MixtureInput input,
  }) {
    _editable(context);
    if (context.farmId != input.farmId ||
        context.groupId != input.groupId ||
        context.mixtureId != input.mixtureId) {
      throw ArgumentError('Captured food cannot change source scope');
    }
    return GroupFeedOperation._(input.farmId, 'actualizar_mezcla_grupo_v1', {
      ..._input(input),
      'p_operation_id': newFoodUuid(),
      'p_period_id': context.periodId,
      'p_expected_updated_at': context.assignmentUpdatedAt,
      'p_fecha_termino': input.endDate == null ? null : _date(input.endDate!),
    });
  }

  factory GroupFeedOperation.delete(GroupFeedEditContext context) {
    _editable(context);
    return GroupFeedOperation._(context.farmId, 'eliminar_mezcla_grupo_v1', {
      'p_granja_id': context.farmId,
      'p_operation_id': newFoodUuid(),
      'p_period_id': context.periodId,
      'p_mezcla_id': context.mixtureId,
      'p_expected_updated_at': context.assignmentUpdatedAt,
    });
  }

  final String farmId;
  final String rpc;
  final Map<String, dynamic> params;
  static void _editable(GroupFeedEditContext context) {
    if (!context.canEdit || !context.isOpen) {
      throw StateError('Native food is read-only');
    }
  }

  static Map<String, dynamic> _input(MixtureInput input) {
    if (input.validate() case final error?) throw ArgumentError(error);
    return {
      'p_granja_id': input.farmId,
      'p_mezcla_id': input.mixtureId,
      'p_fecha_inicio': _date(input.startDate),
      'p_grupo_id': input.groupId,
      'p_ingredientes': List.unmodifiable(
        input.ingredients.map((line) => Map.unmodifiable(line.toJson())),
      ),
    };
  }

  static String _date(DateTime date) => date.toIso8601String().substring(0, 10);
}
