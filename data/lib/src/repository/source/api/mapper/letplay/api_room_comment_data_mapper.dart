import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_proposal_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiRoomCommentDataMapper extends BaseDataMapper<ApiRoomCommentData, RoomComment> {
  @override
  RoomComment mapToEntity(ApiRoomCommentData? data) {
    return RoomComment(
      id: data?.id ?? RoomComment.defaultId,
      displayName: data?.displayName ?? RoomComment.defaultDisplayName,
      content: data?.content ?? RoomComment.defaultContent,
      createdAt: parseRoomInstant(data?.createdAt) ?? RoomComment.defaultCreatedAt,
      writtenByMe: data?.writtenByMe ?? RoomComment.defaultWrittenByMe,
    );
  }
}
