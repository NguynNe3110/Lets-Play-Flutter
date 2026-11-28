import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_event_data.dart';
import '../../model/letplay/api_room_event_envelope.dart';
import 'api_room_presence_event_data_mapper.dart';
import 'api_room_proposal_created_event_data_mapper.dart';
import 'api_room_ready_event_data_mapper.dart';
import 'api_room_updated_event_data_mapper.dart';

@Injectable()
class ApiRoomEventDataMapper extends BaseDataMapper<ApiRoomEventEnvelope, RoomEvent> {
  const ApiRoomEventDataMapper(
    this._ready,
    this._updated,
    this._presence,
    this._proposalCreated,
  );

  final ApiRoomReadyEventDataMapper _ready;
  final ApiRoomUpdatedEventDataMapper _updated;
  final ApiRoomPresenceEventDataMapper _presence;
  final ApiRoomProposalCreatedEventDataMapper _proposalCreated;

  @override
  RoomEvent mapToEntity(ApiRoomEventEnvelope? data) {
    try {
      if (data == null) {
        throw const FormatException('Missing event');
      }
      return switch (data.type) {
        'ready' => RoomEvent.ready(
            _ready.mapToEntity(ApiRoomReadyEventData.fromJson(data.payload))),
        'room.updated' => RoomEvent.updated(
            _updated.mapToEntity(ApiRoomUpdatedEventData.fromJson(data.payload))),
        'room.presence' => RoomEvent.presence(
            _presence.mapToEntity(ApiRoomPresenceEventData.fromJson(data.payload))),
        'room.proposal-created' => RoomEvent.proposalCreated(
            _proposalCreated.mapToEntity(ApiRoomProposalCreatedEventData.fromJson(data.payload))),
        _ => throw const FormatException('Unsupported event'),
      };
    } catch (_) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
  }
}
