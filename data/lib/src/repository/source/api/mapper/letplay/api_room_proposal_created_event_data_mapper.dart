import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_event_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiRoomProposalCreatedEventDataMapper extends BaseDataMapper<ApiRoomProposalCreatedEventData, RoomProposalCreatedEvent> {
  @override
  RoomProposalCreatedEvent mapToEntity(ApiRoomProposalCreatedEventData? data) {
    return RoomProposalCreatedEvent(
      roomId: data?.roomId ?? RoomProposalCreatedEvent.defaultRoomId,
      proposalId: data?.proposalId ?? RoomProposalCreatedEvent.defaultProposalId,
      title: data?.title ?? RoomProposalCreatedEvent.defaultTitle,
      createdAt: parseRoomInstant(data?.createdAt) ?? RoomProposalCreatedEvent.defaultCreatedAt,
    );
  }
}
