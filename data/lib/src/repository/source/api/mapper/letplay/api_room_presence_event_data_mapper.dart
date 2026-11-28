import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_event_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiRoomPresenceEventDataMapper extends BaseDataMapper<ApiRoomPresenceEventData, RoomPresenceEvent> {
  @override
  RoomPresenceEvent mapToEntity(ApiRoomPresenceEventData? data) {
    return RoomPresenceEvent(
      roomId: data?.roomId ?? RoomPresenceEvent.defaultRoomId,
      membershipId: data?.membershipId ?? RoomPresenceEvent.defaultMembershipId,
      online: data?.online ?? RoomPresenceEvent.defaultOnline,
      onlineMembershipIds: data?.onlineMembershipIds ?? RoomPresenceEvent.defaultOnlineMembershipIds,
      revision: data?.revision ?? RoomPresenceEvent.defaultRevision,
      changedAt: parseRoomInstant(data?.changedAt) ?? RoomPresenceEvent.defaultChangedAt,
    );
  }
}
