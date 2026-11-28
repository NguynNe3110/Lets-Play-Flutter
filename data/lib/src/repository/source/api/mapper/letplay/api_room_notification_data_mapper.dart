import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_collaboration_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiRoomNotificationDataMapper extends BaseDataMapper<ApiRoomNotificationData, RoomNotification> {
  @override
  RoomNotification mapToEntity(ApiRoomNotificationData? data) {
    return RoomNotification(
      id: data?.id ?? RoomNotification.defaultId,
      type: data?.type ?? RoomNotification.defaultType,
      title: data?.title ?? RoomNotification.defaultTitle,
      body: data?.body ?? RoomNotification.defaultBody,
      createdAt: parseRoomInstant(data?.createdAt) ?? RoomNotification.defaultCreatedAt,
      read: data?.read ?? RoomNotification.defaultRead,
    );
  }
}
