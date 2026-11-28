import 'package:freezed_annotation/freezed_annotation.dart';

import 'enum/lets_play_enum.dart';

part 'room_collaboration.freezed.dart';

@freezed
abstract class RoomCollaboration with _$RoomCollaboration {
  const factory RoomCollaboration({
    @Default(RoomCollaboration.defaultAttendance) List<MemberAttendance> attendance,
    @Default(RoomCollaboration.defaultPreferences) List<MemberPreference> preferences,
    @Default(RoomCollaboration.defaultRides) List<MemberRide> rides,
    @Default(RoomCollaboration.defaultNotifications) List<RoomNotification> notifications,
    @Default(RoomCollaboration.defaultPlanHistory) List<PlanHistoryEntry> planHistory,
  }) = _RoomCollaboration;

  static const defaultAttendance = <MemberAttendance>[];
  static const defaultPreferences = <MemberPreference>[];
  static const defaultRides = <MemberRide>[];
  static const defaultNotifications = <RoomNotification>[];
  static const defaultPlanHistory = <PlanHistoryEntry>[];
}

@freezed
abstract class MemberAttendance with _$MemberAttendance {
  const factory MemberAttendance({
    @Default(MemberAttendance.defaultMembershipId) String membershipId,
    @Default(MemberAttendance.defaultDisplayName) String displayName,
    @Default(MemberAttendance.defaultStatus) AttendanceStatus status,
  }) = _MemberAttendance;

  static const defaultMembershipId = '';
  static const defaultDisplayName = '';
  static const defaultStatus = AttendanceStatus.noResponse;
}

/// Member preferences. Budget values are integer VND.
@freezed
abstract class MemberPreference with _$MemberPreference {
  const factory MemberPreference({
    @Default(MemberPreference.defaultMembershipId) String membershipId,
    @Default(MemberPreference.defaultPreferences) String? preferences,
    @Default(MemberPreference.defaultBudgetMin) int? budgetMin,
    @Default(MemberPreference.defaultBudgetMax) int? budgetMax,
  }) = _MemberPreference;

  static const defaultMembershipId = '';
  static const String? defaultPreferences = null;
  static const int? defaultBudgetMin = null;
  static const int? defaultBudgetMax = null;
}

@freezed
abstract class MemberRide with _$MemberRide {
  const factory MemberRide({
    @Default(MemberRide.defaultMembershipId) String membershipId,
    @Default(MemberRide.defaultDisplayName) String displayName,
    @Default(MemberRide.defaultRegistered) bool registered,
    @Default(MemberRide.defaultHasVehicle) bool hasVehicle,
    @Default(MemberRide.defaultSeatsAvailable) int seatsAvailable,
    @Default(MemberRide.defaultPickupArea) String? pickupArea,
    @Default(MemberRide.defaultNote) String? note,
  }) = _MemberRide;

  static const defaultMembershipId = '';
  static const defaultDisplayName = '';
  static const defaultRegistered = false;
  static const defaultHasVehicle = false;
  static const defaultSeatsAvailable = 0;
  static const String? defaultPickupArea = null;
  static const String? defaultNote = null;
}

@freezed
abstract class RoomNotification with _$RoomNotification {
  const factory RoomNotification({
    @Default(RoomNotification.defaultId) String id,
    @Default(RoomNotification.defaultType) String type,
    @Default(RoomNotification.defaultTitle) String title,
    @Default(RoomNotification.defaultBody) String body,
    @Default(RoomNotification.defaultCreatedAt) DateTime? createdAt,
    @Default(RoomNotification.defaultRead) bool read,
  }) = _RoomNotification;

  static const defaultId = '';
  static const defaultType = '';
  static const defaultTitle = '';
  static const defaultBody = '';
  static const DateTime? defaultCreatedAt = null;
  static const defaultRead = false;
}

@freezed
abstract class PlanHistoryEntry with _$PlanHistoryEntry {
  const factory PlanHistoryEntry({
    @Default(PlanHistoryEntry.defaultId) String id,
    @Default(PlanHistoryEntry.defaultActor) String actor,
    @Default(PlanHistoryEntry.defaultSummary) String summary,
    @Default(PlanHistoryEntry.defaultCreatedAt) DateTime? createdAt,
  }) = _PlanHistoryEntry;

  static const defaultId = '';
  static const defaultActor = '';
  static const defaultSummary = '';
  static const DateTime? defaultCreatedAt = null;
}
