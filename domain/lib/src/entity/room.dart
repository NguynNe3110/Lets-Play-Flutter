import 'package:freezed_annotation/freezed_annotation.dart';

import 'availability_slot.dart';
import 'enum/lets_play_enum.dart';
import 'proposal.dart';

part 'room.freezed.dart';

/// Room detail. UUID identifiers are strings; monetary amounts are integer VND.
/// `eventDate` (YYYY-MM-DD) and `eventTime` (HH:mm:ss) remain timezone-free.
/// `accessToken` is nullable and only issued once for guest create/join.
@freezed
abstract class Room with _$Room {
  const factory Room({
    @Default(Room.defaultId) String id,
    @Default(Room.defaultName) String name,
    @Default(Room.defaultInviteCode) String inviteCode,
    @Default(Room.defaultPhase) RoomPhase phase,
    @Default(Room.defaultStatus) RoomStatus status,
    @Default(Room.defaultEventDate) String? eventDate,
    @Default(Room.defaultEventTime) String? eventTime,
    @Default(Room.defaultRegion) String? region,
    @Default(Room.defaultCreatedAt) DateTime? createdAt,
    @Default(Room.defaultRevision) int revision,
    @Default(Room.defaultMemberCount) int memberCount,
    @Default(Room.defaultMember) RoomMember? member,
    @Default(Room.defaultMembers) List<RoomMember> members,
    @Default(Room.defaultAccessToken) String? accessToken,
    @Default(Room.defaultSelectedProposalId) String? selectedProposalId,
    @Default(Room.defaultProposals) List<Proposal> proposals,
    @Default(Room.defaultAvailabilitySlots) List<AvailabilitySlot> availabilitySlots,
    @Default(Room.defaultAvailabilityTitle) String? availabilityTitle,
    @Default(Room.defaultPlanNotes) String? planNotes,
    @Default(Room.defaultEventLatitude) double? eventLatitude,
    @Default(Room.defaultEventLongitude) double? eventLongitude,
    @Default(Room.defaultMeetupLatitude) double? meetupLatitude,
    @Default(Room.defaultMeetupLongitude) double? meetupLongitude,
    @Default(Room.defaultWeatherFallback) String? weatherFallback,
    @Default(Room.defaultSelectedProposalIds) List<String> selectedProposalIds,
    @Default(Room.defaultEndedAt) DateTime? endedAt,
  }) = _Room;

  static const defaultId = '';
  static const defaultName = '';
  static const defaultInviteCode = '';
  static const defaultPhase = RoomPhase.unknown;
  static const defaultStatus = RoomStatus.unknown;
  static const String? defaultEventDate = null;
  static const String? defaultEventTime = null;
  static const String? defaultRegion = null;
  static const DateTime? defaultCreatedAt = null;
  static const defaultRevision = 0;
  static const defaultMemberCount = 0;
  static const RoomMember? defaultMember = null;
  static const defaultMembers = <RoomMember>[];
  static const String? defaultAccessToken = null;
  static const String? defaultSelectedProposalId = null;
  static const defaultProposals = <Proposal>[];
  static const defaultAvailabilitySlots = <AvailabilitySlot>[];
  static const String? defaultAvailabilityTitle = null;
  static const String? defaultPlanNotes = null;
  static const double? defaultEventLatitude = null;
  static const double? defaultEventLongitude = null;
  static const double? defaultMeetupLatitude = null;
  static const double? defaultMeetupLongitude = null;
  static const String? defaultWeatherFallback = null;
  static const defaultSelectedProposalIds = <String>[];
  static const DateTime? defaultEndedAt = null;
}

@freezed
abstract class RoomMember with _$RoomMember {
  const factory RoomMember({
    @Default(RoomMember.defaultId) String id,
    @Default(RoomMember.defaultDisplayName) String displayName,
    @Default(RoomMember.defaultRole) RoomRole role,
    @Default(RoomMember.defaultOnline) bool online,
  }) = _RoomMember;

  static const defaultId = '';
  static const defaultDisplayName = '';
  static const defaultRole = RoomRole.unknown;
  static const defaultOnline = false;
}

/// Room preview. Date and time remain timezone-free.
@freezed
abstract class RoomPreview with _$RoomPreview {
  const factory RoomPreview({
    @Default(RoomPreview.defaultId) String id,
    @Default(RoomPreview.defaultName) String name,
    @Default(RoomPreview.defaultInviteCode) String inviteCode,
    @Default(RoomPreview.defaultStatus) RoomStatus status,
    @Default(RoomPreview.defaultPhase) RoomPhase phase,
    @Default(RoomPreview.defaultMemberCount) int memberCount,
    @Default(RoomPreview.defaultEventDate) String? eventDate,
    @Default(RoomPreview.defaultEventTime) String? eventTime,
    @Default(RoomPreview.defaultRegion) String? region,
  }) = _RoomPreview;

  static const defaultId = '';
  static const defaultName = '';
  static const defaultInviteCode = '';
  static const defaultStatus = RoomStatus.unknown;
  static const defaultPhase = RoomPhase.unknown;
  static const defaultMemberCount = 0;
  static const String? defaultEventDate = null;
  static const String? defaultEventTime = null;
  static const String? defaultRegion = null;
}

/// Room listed by /api/auth/rooms. Date and time remain timezone-free.
@freezed
abstract class AccountRoom with _$AccountRoom {
  const factory AccountRoom({
    @Default(AccountRoom.defaultId) String id,
    @Default(AccountRoom.defaultName) String name,
    @Default(AccountRoom.defaultInviteCode) String inviteCode,
    @Default(AccountRoom.defaultPhase) RoomPhase phase,
    @Default(AccountRoom.defaultStatus) RoomStatus status,
    @Default(AccountRoom.defaultEventDate) String? eventDate,
    @Default(AccountRoom.defaultEventTime) String? eventTime,
    @Default(AccountRoom.defaultRegion) String? region,
    @Default(AccountRoom.defaultCreatedAt) DateTime? createdAt,
    @Default(AccountRoom.defaultRevision) int revision,
    @Default(AccountRoom.defaultMemberCount) int memberCount,
    @Default(AccountRoom.defaultRole) RoomRole role,
  }) = _AccountRoom;

  static const defaultId = '';
  static const defaultName = '';
  static const defaultInviteCode = '';
  static const defaultPhase = RoomPhase.unknown;
  static const defaultStatus = RoomStatus.unknown;
  static const String? defaultEventDate = null;
  static const String? defaultEventTime = null;
  static const String? defaultRegion = null;
  static const DateTime? defaultCreatedAt = null;
  static const defaultRevision = 0;
  static const defaultMemberCount = 0;
  static const defaultRole = RoomRole.unknown;
}

@freezed
abstract class MyRoom with _$MyRoom {
  const factory MyRoom({
    @Default(MyRoom.defaultRoomId) String roomId,
    @Default(MyRoom.defaultName) String name,
    @Default(MyRoom.defaultInviteCode) String inviteCode,
    @Default(MyRoom.defaultPhase) RoomPhase phase,
    @Default(MyRoom.defaultViewerRole) RoomRole viewerRole,
    @Default(MyRoom.defaultMemberCount) int memberCount,
    @Default(MyRoom.defaultRevision) int revision,
    @Default(MyRoom.defaultUpdatedAt) DateTime? updatedAt,
  }) = _MyRoom;

  static const defaultRoomId = '';
  static const defaultName = '';
  static const defaultInviteCode = '';
  static const defaultPhase = RoomPhase.unknown;
  static const defaultViewerRole = RoomRole.unknown;
  static const defaultMemberCount = 0;
  static const defaultRevision = 0;
  static const DateTime? defaultUpdatedAt = null;
}
