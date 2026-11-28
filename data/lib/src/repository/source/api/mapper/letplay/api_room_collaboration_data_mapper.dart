import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_collaboration_data.dart';
import 'api_member_attendance_data_mapper.dart';
import 'api_member_preference_data_mapper.dart';
import 'api_member_ride_data_mapper.dart';
import 'api_plan_history_entry_data_mapper.dart';
import 'api_room_notification_data_mapper.dart';

@Injectable()
class ApiRoomCollaborationDataMapper extends BaseDataMapper<ApiRoomCollaborationData, RoomCollaboration> {
  const ApiRoomCollaborationDataMapper(
    this._memberAttendanceDataMapper,
    this._memberPreferenceDataMapper,
    this._memberRideDataMapper,
    this._roomNotificationDataMapper,
    this._planHistoryEntryDataMapper,
  );

  final ApiMemberAttendanceDataMapper _memberAttendanceDataMapper;
  final ApiMemberPreferenceDataMapper _memberPreferenceDataMapper;
  final ApiMemberRideDataMapper _memberRideDataMapper;
  final ApiRoomNotificationDataMapper _roomNotificationDataMapper;
  final ApiPlanHistoryEntryDataMapper _planHistoryEntryDataMapper;

  @override
  RoomCollaboration mapToEntity(ApiRoomCollaborationData? data) {
    return RoomCollaboration(
      attendance: data?.attendance == null
          ? RoomCollaboration.defaultAttendance
          : _memberAttendanceDataMapper.mapToListEntity(data!.attendance),
      preferences: data?.preferences == null
          ? RoomCollaboration.defaultPreferences
          : _memberPreferenceDataMapper.mapToListEntity(data!.preferences),
      rides: data?.rides == null
          ? RoomCollaboration.defaultRides
          : _memberRideDataMapper.mapToListEntity(data!.rides),
      notifications: data?.notifications == null
          ? RoomCollaboration.defaultNotifications
          : _roomNotificationDataMapper.mapToListEntity(data!.notifications),
      planHistory: data?.planHistory == null
          ? RoomCollaboration.defaultPlanHistory
          : _planHistoryEntryDataMapper.mapToListEntity(data!.planHistory),
    );
  }
}
