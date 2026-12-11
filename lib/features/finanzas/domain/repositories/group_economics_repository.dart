import '../entities/group_economics.dart';

abstract interface class GroupEconomicsRepository {
  Future<GroupEconomicsPage> fetchPage(
    String farmId, {
    GroupEconomicsCursor? cursor,
  });
}
