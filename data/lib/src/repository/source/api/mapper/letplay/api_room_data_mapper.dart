import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_data.dart';
import 'api_availability_slot_data_mapper.dart';
import 'api_proposal_data_mapper.dart';
import 'api_room_member_data_mapper.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiRoomDataMapper extends BaseDataMapper<ApiRoomData, Room> {
  const ApiRoomDataMapper(
    this._roomMemberDataMapper,
    this._proposalDataMapper,
    this._availabilitySlotDataMapper,
  );

  final ApiRoomMemberDataMapper _roomMemberDataMapper;
  final ApiProposalDataMapper _proposalDataMapper;
  final ApiAvailabilitySlotDataMapper _availabilitySlotDataMapper;

  @override
  Room mapToEntity(ApiRoomData? data) {
    return Room(
      id: data?.id ?? Room.defaultId,
      name: data?.name ?? Room.defaultName,
      inviteCode: data?.inviteCode ?? Room.defaultInviteCode,
      phase: RoomPhase.values.firstWhere(
        (value) => value.serverValue == data?.phase,
        orElse: () => Room.defaultPhase,
      ),
      status: RoomStatus.values.firstWhere(
        (value) => value.serverValue == data?.status,
        orElse: () => Room.defaultStatus,
      ),
      eventDate: data?.eventDate ?? Room.defaultEventDate,
      eventTime: data?.eventTime ?? Room.defaultEventTime,
      region: data?.region ?? Room.defaultRegion,
      createdAt: parseRoomInstant(data?.createdAt) ?? Room.defaultCreatedAt,
      revision: data?.revision ?? Room.defaultRevision,
      memberCount: data?.memberCount ?? Room.defaultMemberCount,
      member: data?.member == null
          ? Room.defaultMember
          : _roomMemberDataMapper.mapToEntity(data!.member),
      members: data?.members == null
          ? Room.defaultMembers
          : _roomMemberDataMapper.mapToListEntity(data!.members),
      accessToken: data?.accessToken ?? Room.defaultAccessToken,
      selectedProposalId: data?.selectedProposalId ?? Room.defaultSelectedProposalId,
      proposals: data?.proposals == null
          ? Room.defaultProposals
          : _proposalDataMapper.mapToListEntity(data!.proposals),
      availabilitySlots: data?.availabilitySlots == null
          ? Room.defaultAvailabilitySlots
          : _availabilitySlotDataMapper.mapToListEntity(data!.availabilitySlots),
      availabilityTitle: data?.availabilityTitle ?? Room.defaultAvailabilityTitle,
      planNotes: data?.planNotes ?? Room.defaultPlanNotes,
      eventLatitude: data?.eventLatitude ?? Room.defaultEventLatitude,
      eventLongitude: data?.eventLongitude ?? Room.defaultEventLongitude,
      meetupLatitude: data?.meetupLatitude ?? Room.defaultMeetupLatitude,
      meetupLongitude: data?.meetupLongitude ?? Room.defaultMeetupLongitude,
      weatherFallback: data?.weatherFallback ?? Room.defaultWeatherFallback,
      selectedProposalIds: data?.selectedProposalIds ?? Room.defaultSelectedProposalIds,
      endedAt: parseRoomInstant(data?.endedAt) ?? Room.defaultEndedAt,
    );
  }
}
