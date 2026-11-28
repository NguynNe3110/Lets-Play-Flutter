import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_data.dart';

@Injectable()
class ApiRoomPreviewDataMapper extends BaseDataMapper<ApiRoomPreviewData, RoomPreview> {
  @override
  RoomPreview mapToEntity(ApiRoomPreviewData? data) {
    return RoomPreview(
      id: data?.id ?? RoomPreview.defaultId,
      name: data?.name ?? RoomPreview.defaultName,
      inviteCode: data?.inviteCode ?? RoomPreview.defaultInviteCode,
      status: RoomStatus.values.firstWhere(
        (value) => value.serverValue == data?.status,
        orElse: () => RoomPreview.defaultStatus,
      ),
      phase: RoomPhase.values.firstWhere(
        (value) => value.serverValue == data?.phase,
        orElse: () => RoomPreview.defaultPhase,
      ),
      memberCount: data?.memberCount ?? RoomPreview.defaultMemberCount,
      eventDate: data?.eventDate ?? RoomPreview.defaultEventDate,
      eventTime: data?.eventTime ?? RoomPreview.defaultEventTime,
      region: data?.region ?? RoomPreview.defaultRegion,
    );
  }
}
