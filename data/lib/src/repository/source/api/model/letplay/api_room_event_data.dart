import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_room_event_data.freezed.dart';
part 'api_room_event_data.g.dart';

@freezed
abstract class ApiRoomReadyEventData with _$ApiRoomReadyEventData {
  const ApiRoomReadyEventData._();

  const factory ApiRoomReadyEventData({
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'revision') int? revision,
  }) = _ApiRoomReadyEventData;

  factory ApiRoomReadyEventData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomReadyEventDataFromJson(json);
}

@freezed
abstract class ApiRoomUpdatedEventData with _$ApiRoomUpdatedEventData {
  const ApiRoomUpdatedEventData._();

  const factory ApiRoomUpdatedEventData({
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'changedAt') String? changedAt,
  }) = _ApiRoomUpdatedEventData;

  factory ApiRoomUpdatedEventData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomUpdatedEventDataFromJson(json);
}

@freezed
abstract class ApiRoomPresenceEventData with _$ApiRoomPresenceEventData {
  const ApiRoomPresenceEventData._();

  const factory ApiRoomPresenceEventData({
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'membershipId') String? membershipId,
    @JsonKey(name: 'online') bool? online,
    @JsonKey(name: 'onlineMembershipIds') List<String>? onlineMembershipIds,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'changedAt') String? changedAt,
  }) = _ApiRoomPresenceEventData;

  factory ApiRoomPresenceEventData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomPresenceEventDataFromJson(json);
}

@freezed
abstract class ApiRoomProposalCreatedEventData with _$ApiRoomProposalCreatedEventData {
  const ApiRoomProposalCreatedEventData._();

  const factory ApiRoomProposalCreatedEventData({
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'proposalId') String? proposalId,
    @JsonKey(name: 'title') String? title,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ApiRoomProposalCreatedEventData;

  factory ApiRoomProposalCreatedEventData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomProposalCreatedEventDataFromJson(json);
}
