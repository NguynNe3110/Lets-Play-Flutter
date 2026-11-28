import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiMyRoomDataMapper extends BaseDataMapper<ApiMyRoomData, MyRoom> {
  @override
  MyRoom mapToEntity(ApiMyRoomData? data) {
    return MyRoom(
      roomId: data?.roomId ?? MyRoom.defaultRoomId,
      name: data?.name ?? MyRoom.defaultName,
      inviteCode: data?.inviteCode ?? MyRoom.defaultInviteCode,
      phase: RoomPhase.values.firstWhere(
        (value) => value.serverValue == data?.phase,
        orElse: () => MyRoom.defaultPhase,
      ),
      viewerRole: RoomRole.values.firstWhere(
        (value) => value.serverValue == data?.viewerRole,
        orElse: () => MyRoom.defaultViewerRole,
      ),
      memberCount: data?.memberCount ?? MyRoom.defaultMemberCount,
      revision: data?.revision ?? MyRoom.defaultRevision,
      updatedAt: parseRoomInstant(data?.updatedAt) ?? MyRoom.defaultUpdatedAt,
    );
  }
}
