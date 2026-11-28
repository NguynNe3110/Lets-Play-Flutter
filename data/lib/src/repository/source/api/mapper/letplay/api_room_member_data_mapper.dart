import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_data.dart';

@Injectable()
class ApiRoomMemberDataMapper extends BaseDataMapper<ApiRoomMemberData, RoomMember> {
  @override
  RoomMember mapToEntity(ApiRoomMemberData? data) {
    return RoomMember(
      id: data?.id ?? RoomMember.defaultId,
      displayName: data?.displayName ?? RoomMember.defaultDisplayName,
      role: RoomRole.values.firstWhere(
        (value) => value.serverValue == data?.role,
        orElse: () => RoomMember.defaultRole,
      ),
      online: data?.online ?? RoomMember.defaultOnline,
    );
  }
}
