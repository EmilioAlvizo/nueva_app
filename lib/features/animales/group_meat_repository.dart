import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'group_meat_admission.dart';
import 'group_meat_baseline.dart';
import 'group_meat_sale.dart';
import '../comida/group_feed_operation.dart';
import '../finanzas/domain/entities/group_economics.dart';
import '../finanzas/data/repositories/supabase_group_economics_repository.dart';

abstract interface class GroupMeatRepository {
  Future<GroupMeatSaleReceipt> sell(GroupMeatSale request);
  Future<List<GroupEconomicsPeriod>> periods(String farmId);
  Future<GroupFeedEditContext> feedContext(String farmId, String mixtureId);
  Future<void> writeFeed(GroupFeedOperation request);
  Future<GroupMeatAdmissionReceipt> admit(GroupMeatAdmission request);
  Future<List<GroupMeatBaselineAnimal>> baselineAnimals({
    required String farmId,
    required String groupId,
    required String purposeId,
  });
  Future<GroupMeatBaselineReceipt> activateBaseline(GroupMeatBaseline request);
}

final class SupabaseGroupMeatRepository implements GroupMeatRepository {
  const SupabaseGroupMeatRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<GroupMeatSaleReceipt> sell(GroupMeatSale request) async =>
      GroupMeatSaleReceipt.decode(
        await _client.rpc(
          'registrar_venta_grupo_carne_v1',
          params: request.toRpcParams(),
        ),
        request,
      );

  @override
  Future<List<GroupEconomicsPeriod>> periods(String farmId) async {
    final reader = SupabaseGroupEconomicsRepository(_client);
    final result = <GroupEconomicsPeriod>[];
    final ids = <String>{};
    GroupEconomicsCursor? cursor;
    var pages = 0;
    do {
      if (++pages > 100) {
        throw const FormatException(
          'Native target coverage exceeds form limit',
        );
      }
      final page = await reader.fetchPage(farmId, cursor: cursor);
      for (final period in page.items) {
        if (!ids.add(period.periodId)) {
          throw const FormatException('Repeated native period');
        }
        result.add(period);
      }
      cursor = page.nextCursor;
    } while (cursor != null);
    return List.unmodifiable(result);
  }

  @override
  Future<GroupFeedEditContext> feedContext(
    String farmId,
    String mixtureId,
  ) async {
    final raw = await _client.rpc(
      'obtener_contexto_mezcla_grupo_v1',
      params: {'p_granja_id': farmId, 'p_mezcla_id': mixtureId},
    );
    return GroupFeedEditContext.decode(raw as Map, farmId, mixtureId);
  }

  @override
  Future<void> writeFeed(GroupFeedOperation request) async {
    final raw = await _client.rpc(
      request.rpc,
      params: Map<String, dynamic>.from(request.params),
    );
    if (raw is! Map ||
        raw['contract_version'] != 'group-economics.forward.v3' ||
        raw['operation_id'] != request.params['p_operation_id'] ||
        raw['period_id'] != request.params['p_period_id'] ||
        raw['mixture_id'] != request.params['p_mezcla_id']) {
      throw const FormatException('Invalid native food receipt');
    }
  }

  @override
  Future<List<GroupMeatBaselineAnimal>> baselineAnimals({
    required String farmId,
    required String groupId,
    required String purposeId,
  }) async {
    final result = <GroupMeatBaselineAnimal>[];
    // Keyset pagination also handles server response caps smaller than our page.
    String? after;
    while (true) {
      var query = _client
          .from('animales')
          .select(
            'id,granja_id,grupo_id,proposito_id,brazalete,costo_adquisicion::text',
          )
          .eq('granja_id', farmId)
          .eq('grupo_id', groupId)
          .eq('proposito_id', purposeId)
          .eq('activo', true)
          .isFilter('baja_id', null);
      if (after != null) query = query.gt('id', after);
      final rows = await query.order('id').limit(100);
      if (rows.isEmpty) break;
      for (final row in rows) {
        final cost = row['costo_adquisicion'];
        if ((cost != null && cost is! String) ||
            row['granja_id'] != farmId ||
            row['grupo_id'] != groupId ||
            row['proposito_id'] != purposeId) {
          throw const FormatException('Invalid exact baseline source');
        }
        final id = _id(row['id']);
        if (after != null && id.compareTo(after) <= 0) {
          throw const FormatException('Nonadvancing baseline page');
        }
        result.add(
          GroupMeatBaselineAnimal(
            id: id,
            farmId: farmId,
            groupId: groupId,
            purposeId: purposeId,
            bracelet: row['brazalete'] as int?,
            knownCost: cost as String?,
          ),
        );
        after = id;
      }
    }
    return List.unmodifiable(result);
  }

  @override
  Future<GroupMeatBaselineReceipt> activateBaseline(
    GroupMeatBaseline request,
  ) async {
    final raw = await _client.rpc(
      'activar_base_grupo_carne_v1',
      params: request.toRpcParams(),
    );
    if (raw is! Map ||
        raw['contract_version'] != 'group-economics.forward.v3' ||
        raw['receipt_version'] != 'group-meat-baseline.v1' ||
        raw['operation_id'] != request.operationId ||
        raw['replayed'] is! bool ||
        raw['animal_ids'] is! List) {
      throw const FormatException('Invalid native baseline receipt');
    }
    final ids = raw['animal_ids'] as List;
    if (ids.length != request.costs.length ||
        Iterable<int>.generate(
          ids.length,
        ).any((index) => ids[index] != request.costs[index]['animal_id'])) {
      throw const FormatException('Baseline child identities differ');
    }
    return GroupMeatBaselineReceipt(
      periodId: _id(raw['period_id']),
      effectiveAt: DateTime.parse(raw['effective_at'] as String),
      replayed: raw['replayed'] as bool,
    );
  }

  @override
  Future<GroupMeatAdmissionReceipt> admit(GroupMeatAdmission request) async {
    final Object? raw;
    try {
      raw = await _client.rpc(
        'registrar_alta_grupo_carne_v1',
        params: request.toRpcParams(),
      );
    } on PostgrestException catch (error) {
      if (error.code == '23514' && error.details is String) {
        Object? detail;
        try {
          detail = jsonDecode(error.details as String);
        } on FormatException {
          detail = null;
        }
        if (detail is Map &&
            detail['contract_version'] == 'group-economics.forward.v3' &&
            detail['code'] == 'baseline_required') {
          throw const GroupMeatBaselineRequired();
        }
      }
      rethrow;
    }
    if (raw is! Map ||
        raw['contract_version'] != 'group-economics.forward.v3' ||
        raw['receipt_version'] != 'group-meat-admission.v1' ||
        raw['operation_id'] != request.operationId ||
        raw['replayed'] is! bool ||
        raw['animal_ids'] is! List) {
      throw const FormatException('Invalid native admission receipt');
    }
    final ids = raw['animal_ids'] as List;
    if (ids.length != request.animals.length ||
        Iterable<int>.generate(
          ids.length,
        ).any((index) => ids[index] != request.animals[index]['animal_id'])) {
      throw const FormatException('Admission child identities differ');
    }
    return GroupMeatAdmissionReceipt(
      altaId: _id(raw['alta_id']),
      periodId: _id(raw['period_id']),
      effectiveOn: DateTime.parse(raw['effective_on'] as String),
      replayed: raw['replayed'] as bool,
    );
  }

  static String _id(Object? value) {
    if (value is! String ||
        !RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        ).hasMatch(value)) {
      throw const FormatException('Invalid native receipt identity');
    }
    return value;
  }
}
