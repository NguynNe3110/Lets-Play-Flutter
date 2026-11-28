import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_room_collaboration_data.freezed.dart';
part 'api_room_collaboration_data.g.dart';

@freezed
abstract class ApiRoomCollaborationData with _$ApiRoomCollaborationData {
  const ApiRoomCollaborationData._();

  const factory ApiRoomCollaborationData({
    @JsonKey(name: 'attendance') List<ApiMemberAttendanceData>? attendance,
    @JsonKey(name: 'preferences') List<ApiMemberPreferenceData>? preferences,
    @JsonKey(name: 'rides') List<ApiMemberRideData>? rides,
    @JsonKey(name: 'notifications') List<ApiRoomNotificationData>? notifications,
    @JsonKey(name: 'planHistory') List<ApiPlanHistoryEntryData>? planHistory,
  }) = _ApiRoomCollaborationData;

  factory ApiRoomCollaborationData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomCollaborationDataFromJson(json);
}

@freezed
abstract class ApiMemberAttendanceData with _$ApiMemberAttendanceData {
  const ApiMemberAttendanceData._();

  const factory ApiMemberAttendanceData({
    @JsonKey(name: 'membershipId') String? membershipId,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'status') String? status,
  }) = _ApiMemberAttendanceData;

  factory ApiMemberAttendanceData.fromJson(Map<String, dynamic> json) =>
      _$ApiMemberAttendanceDataFromJson(json);
}

@freezed
abstract class ApiMemberPreferenceData with _$ApiMemberPreferenceData {
  const ApiMemberPreferenceData._();

  const factory ApiMemberPreferenceData({
    @JsonKey(name: 'membershipId') String? membershipId,
    @JsonKey(name: 'preferences') String? preferences,
    @JsonKey(name: 'budgetMin') int? budgetMin,
    @JsonKey(name: 'budgetMax') int? budgetMax,
  }) = _ApiMemberPreferenceData;

  factory ApiMemberPreferenceData.fromJson(Map<String, dynamic> json) =>
      _$ApiMemberPreferenceDataFromJson(json);
}

@freezed
abstract class ApiMemberRideData with _$ApiMemberRideData {
  const ApiMemberRideData._();

  const factory ApiMemberRideData({
    @JsonKey(name: 'membershipId') String? membershipId,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'registered') bool? registered,
    @JsonKey(name: 'hasVehicle') bool? hasVehicle,
    @JsonKey(name: 'seatsAvailable') int? seatsAvailable,
    @JsonKey(name: 'pickupArea') String? pickupArea,
    @JsonKey(name: 'note') String? note,
  }) = _ApiMemberRideData;

  factory ApiMemberRideData.fromJson(Map<String, dynamic> json) =>
      _$ApiMemberRideDataFromJson(json);
}

@freezed
abstract class ApiRoomNotificationData with _$ApiRoomNotificationData {
  const ApiRoomNotificationData._();

  const factory ApiRoomNotificationData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'type') String? type,
    @JsonKey(name: 'title') String? title,
    @JsonKey(name: 'body') String? body,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'read') bool? read,
  }) = _ApiRoomNotificationData;

  factory ApiRoomNotificationData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomNotificationDataFromJson(json);
}

@freezed
abstract class ApiPlanHistoryEntryData with _$ApiPlanHistoryEntryData {
  const ApiPlanHistoryEntryData._();

  const factory ApiPlanHistoryEntryData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'actor') String? actor,
    @JsonKey(name: 'summary') String? summary,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ApiPlanHistoryEntryData;

  factory ApiPlanHistoryEntryData.fromJson(Map<String, dynamic> json) =>
      _$ApiPlanHistoryEntryDataFromJson(json);
}
