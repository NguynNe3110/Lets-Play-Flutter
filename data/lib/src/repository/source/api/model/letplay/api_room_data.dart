import 'package:freezed_annotation/freezed_annotation.dart';

import 'api_availability_slot_data.dart';
import 'api_proposal_data.dart';

part 'api_room_data.freezed.dart';
part 'api_room_data.g.dart';

@freezed
abstract class ApiRoomData with _$ApiRoomData {
  const ApiRoomData._();

  const factory ApiRoomData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'inviteCode') String? inviteCode,
    @JsonKey(name: 'phase') String? phase,
    @JsonKey(name: 'status') String? status,
    @JsonKey(name: 'eventDate') String? eventDate,
    @JsonKey(name: 'eventTime') String? eventTime,
    @JsonKey(name: 'region') String? region,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'memberCount') int? memberCount,
    @JsonKey(name: 'member') ApiRoomMemberData? member,
    @JsonKey(name: 'members') List<ApiRoomMemberData>? members,
    @JsonKey(name: 'accessToken') String? accessToken,
    @JsonKey(name: 'selectedProposalId') String? selectedProposalId,
    @JsonKey(name: 'proposals') List<ApiProposalData>? proposals,
    @JsonKey(name: 'availabilitySlots') List<ApiAvailabilitySlotData>? availabilitySlots,
    @JsonKey(name: 'availabilityTitle') String? availabilityTitle,
    @JsonKey(name: 'planNotes') String? planNotes,
    @JsonKey(name: 'eventLatitude') double? eventLatitude,
    @JsonKey(name: 'eventLongitude') double? eventLongitude,
    @JsonKey(name: 'meetupLatitude') double? meetupLatitude,
    @JsonKey(name: 'meetupLongitude') double? meetupLongitude,
    @JsonKey(name: 'weatherFallback') String? weatherFallback,
    @JsonKey(name: 'selectedProposalIds') List<String>? selectedProposalIds,
    @JsonKey(name: 'endedAt') String? endedAt,
  }) = _ApiRoomData;

  factory ApiRoomData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomDataFromJson(json);
}

@freezed
abstract class ApiRoomMemberData with _$ApiRoomMemberData {
  const ApiRoomMemberData._();

  const factory ApiRoomMemberData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'role') String? role,
    @JsonKey(name: 'online') bool? online,
  }) = _ApiRoomMemberData;

  factory ApiRoomMemberData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomMemberDataFromJson(json);
}

@freezed
abstract class ApiRoomPreviewData with _$ApiRoomPreviewData {
  const ApiRoomPreviewData._();

  const factory ApiRoomPreviewData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'inviteCode') String? inviteCode,
    @JsonKey(name: 'status') String? status,
    @JsonKey(name: 'phase') String? phase,
    @JsonKey(name: 'memberCount') int? memberCount,
    @JsonKey(name: 'eventDate') String? eventDate,
    @JsonKey(name: 'eventTime') String? eventTime,
    @JsonKey(name: 'region') String? region,
  }) = _ApiRoomPreviewData;

  factory ApiRoomPreviewData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomPreviewDataFromJson(json);
}

@freezed
abstract class ApiAccountRoomData with _$ApiAccountRoomData {
  const ApiAccountRoomData._();

  const factory ApiAccountRoomData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'inviteCode') String? inviteCode,
    @JsonKey(name: 'phase') String? phase,
    @JsonKey(name: 'status') String? status,
    @JsonKey(name: 'eventDate') String? eventDate,
    @JsonKey(name: 'eventTime') String? eventTime,
    @JsonKey(name: 'region') String? region,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'memberCount') int? memberCount,
    @JsonKey(name: 'role') String? role,
  }) = _ApiAccountRoomData;

  factory ApiAccountRoomData.fromJson(Map<String, dynamic> json) =>
      _$ApiAccountRoomDataFromJson(json);
}

@freezed
abstract class ApiMyRoomData with _$ApiMyRoomData {
  const ApiMyRoomData._();

  const factory ApiMyRoomData({
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'inviteCode') String? inviteCode,
    @JsonKey(name: 'phase') String? phase,
    @JsonKey(name: 'viewerRole') String? viewerRole,
    @JsonKey(name: 'memberCount') int? memberCount,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'updatedAt') String? updatedAt,
  }) = _ApiMyRoomData;

  factory ApiMyRoomData.fromJson(Map<String, dynamic> json) =>
      _$ApiMyRoomDataFromJson(json);
}
