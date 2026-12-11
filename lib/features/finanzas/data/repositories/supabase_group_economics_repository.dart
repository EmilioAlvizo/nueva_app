import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/group_economics.dart';
import '../../domain/repositories/group_economics_repository.dart';
import '../models/group_economics_decoder.dart';

final class SupabaseGroupEconomicsRepository
    implements GroupEconomicsRepository {
  SupabaseGroupEconomicsRepository(this._client);

  final SupabaseClient _client;
  static const pageSize = 25;

  @override
  Future<GroupEconomicsPage> fetchPage(
    String farmId, {
    GroupEconomicsCursor? cursor,
  }) async {
    final response = await _client.rpc<Map<String, dynamic>>(
      'list_group_economics',
      // All five names are required to disambiguate the old four-argument RPC.
      params: {
        'p_granja_id': farmId,
        'p_page_size': pageSize,
        'p_cursor_starts_on': cursor?.startsOn,
        'p_cursor_period_id': cursor?.periodId,
        'p_cursor_read_position': cursor?.readPosition,
      },
    );
    return GroupEconomicsDecoder.decode(
      response,
      farmId,
      pageSize: pageSize,
      cursor: cursor,
    );
  }
}
