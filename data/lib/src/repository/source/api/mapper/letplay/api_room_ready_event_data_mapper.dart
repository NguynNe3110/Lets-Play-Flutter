import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_event_data.dart';

@Injectable()
class ApiRoomReadyEventDataMapper extends BaseDataMapper<ApiRoomReadyEventData, RoomReadyEvent> {
  @override
  RoomReadyEvent mapToEntity(ApiRoomReadyEventData? data) {
    return RoomReadyEvent(
      roomId: data?.roomId ?? RoomReadyEvent.defaultRoomId,
      revision: data?.revision ?? RoomReadyEvent.defaultRevision,
    );
  }
}
