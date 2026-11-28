import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain.dart';

part 'room_event.freezed.dart';

@freezed
sealed class RoomEvent with _$RoomEvent{
  const factory RoomEvent.ready(
    RoomReadyEvent data,
  ) = RoomReady;

  const factory RoomEvent.updated(
    RoomUpdatedEvent data,
  ) = RoomUpdated;

  const factory RoomEvent.presence(
    RoomPresenceEvent data,
  ) = RoomPresence;

  const factory RoomEvent.proposalCreated(
      RoomProposalCreatedEvent data,
  ) = RoomProposalCreated;
}

@freezed
abstract class RoomReadyEvent with _$RoomReadyEvent {
  const factory RoomReadyEvent({
    @Default(RoomReadyEvent.defaultRoomId) String roomId,
    @Default(RoomReadyEvent.defaultRevision) int revision,
  }) = _RoomReadyEvent;

  static const defaultRoomId = '';
  static const defaultRevision = 0;
}

@freezed
abstract class RoomUpdatedEvent with _$RoomUpdatedEvent {
  const factory RoomUpdatedEvent({
    @Default(RoomUpdatedEvent.defaultRoomId) String roomId,
    @Default(RoomUpdatedEvent.defaultRevision) int revision,
    @Default(RoomUpdatedEvent.defaultChangedAt) DateTime? changedAt,
  }) = _RoomUpdatedEvent;

  static const defaultRoomId = '';
  static const defaultRevision = 0;
  static const DateTime? defaultChangedAt = null;
}

@freezed
abstract class RoomPresenceEvent with _$RoomPresenceEvent {
  const factory RoomPresenceEvent({
    @Default(RoomPresenceEvent.defaultRoomId) String roomId,
    @Default(RoomPresenceEvent.defaultMembershipId) String membershipId,
    @Default(RoomPresenceEvent.defaultOnline) bool online,
    @Default(RoomPresenceEvent.defaultOnlineMembershipIds) List<String> onlineMembershipIds,
    @Default(RoomPresenceEvent.defaultRevision) int revision,
    @Default(RoomPresenceEvent.defaultChangedAt) DateTime? changedAt,
  }) = _RoomPresenceEvent;

  static const defaultRoomId = '';
  static const defaultMembershipId = '';
  static const defaultOnline = false;
  static const defaultOnlineMembershipIds = <String>[];
  static const defaultRevision = 0;
  static const DateTime? defaultChangedAt = null;
}

@freezed
abstract class RoomProposalCreatedEvent with _$RoomProposalCreatedEvent {
  const factory RoomProposalCreatedEvent({
    @Default(RoomProposalCreatedEvent.defaultRoomId) String roomId,
    @Default(RoomProposalCreatedEvent.defaultProposalId) String proposalId,
    @Default(RoomProposalCreatedEvent.defaultTitle) String title,
    @Default(RoomProposalCreatedEvent.defaultCreatedAt) DateTime? createdAt,
  }) = _RoomProposalCreatedEvent;

  static const defaultRoomId = '';
  static const defaultProposalId = '';
  static const defaultTitle = '';
  static const DateTime? defaultCreatedAt = null;
}
