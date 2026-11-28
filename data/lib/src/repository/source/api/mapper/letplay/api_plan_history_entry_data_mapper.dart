import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_collaboration_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiPlanHistoryEntryDataMapper extends BaseDataMapper<ApiPlanHistoryEntryData, PlanHistoryEntry> {
  @override
  PlanHistoryEntry mapToEntity(ApiPlanHistoryEntryData? data) {
    return PlanHistoryEntry(
      id: data?.id ?? PlanHistoryEntry.defaultId,
      actor: data?.actor ?? PlanHistoryEntry.defaultActor,
      summary: data?.summary ?? PlanHistoryEntry.defaultSummary,
      createdAt: parseRoomInstant(data?.createdAt) ?? PlanHistoryEntry.defaultCreatedAt,
    );
  }
}
