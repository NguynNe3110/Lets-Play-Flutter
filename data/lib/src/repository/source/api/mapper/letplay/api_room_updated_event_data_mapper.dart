import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_event_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiRoomUpdatedEventDataMapper extends BaseDataMapper<ApiRoomUpdatedEventData, RoomUpdatedEvent> {
  @override
  RoomUpdatedEvent mapToEntity(ApiRoomUpdatedEventData? data) {
    return RoomUpdatedEvent(
      roomId: data?.roomId ?? RoomUpdatedEvent.defaultRoomId,
      revision: data?.revision ?? RoomUpdatedEvent.defaultRevision,
      changedAt: parseRoomInstant(data?.changedAt) ?? RoomUpdatedEvent.defaultChangedAt,
    );
  }
}
