import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiAccountRoomDataMapper extends BaseDataMapper<ApiAccountRoomData, AccountRoom> {
  @override
  AccountRoom mapToEntity(ApiAccountRoomData? data) {
    return AccountRoom(
      id: data?.id ?? AccountRoom.defaultId,
      name: data?.name ?? AccountRoom.defaultName,
      inviteCode: data?.inviteCode ?? AccountRoom.defaultInviteCode,
      phase: RoomPhase.values.firstWhere(
        (value) => value.serverValue == data?.phase,
        orElse: () => AccountRoom.defaultPhase,
      ),
      status: RoomStatus.values.firstWhere(
        (value) => value.serverValue == data?.status,
        orElse: () => AccountRoom.defaultStatus,
      ),
      eventDate: data?.eventDate ?? AccountRoom.defaultEventDate,
      eventTime: data?.eventTime ?? AccountRoom.defaultEventTime,
      region: data?.region ?? AccountRoom.defaultRegion,
      createdAt: parseRoomInstant(data?.createdAt) ?? AccountRoom.defaultCreatedAt,
      revision: data?.revision ?? AccountRoom.defaultRevision,
      memberCount: data?.memberCount ?? AccountRoom.defaultMemberCount,
      role: RoomRole.values.firstWhere(
        (value) => value.serverValue == data?.role,
        orElse: () => AccountRoom.defaultRole,
      ),
    );
  }
}
