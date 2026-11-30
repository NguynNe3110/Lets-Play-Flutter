import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../client/room_api_client.dart';
import '../../model/letplay/api_room_album_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiRoomAlbumDataMapper extends BaseDataMapper<ApiRoomAlbumData, RoomAlbum> {
  ApiRoomAlbumDataMapper(this._client);

  final RoomApiClient _client;

  @override
  RoomAlbum mapToEntity(ApiRoomAlbumData? data) {
    final resolvedCover = _client.resolveMediaUrl(data?.coverPhotoUrl);

    return RoomAlbum(
      id: data?.id ?? RoomAlbum.defaultId,
      roomId: data?.roomId ?? RoomAlbum.defaultRoomId,
      policyMode: AlbumPolicyMode.values.firstWhere(
        (value) => value.serverValue == data?.policyMode,
        orElse: () => RoomAlbum.defaultPolicyMode,
      ),
      windowHours: data?.windowHours,
      endedAt: parseRoomInstant(data?.endedAt),
      deadlineAt: parseRoomInstant(data?.deadlineAt),
      revision: data?.revision ?? RoomAlbum.defaultRevision,
      effectiveWriteState: AlbumWriteState.values.firstWhere(
        (value) => value.serverValue == data?.effectiveWriteState,
        orElse: () => RoomAlbum.defaultEffectiveWriteState,
      ),
      readOnlyReason: data?.readOnlyReason,
      visiblePhotoCount: data?.visiblePhotoCount ?? RoomAlbum.defaultVisiblePhotoCount,
      visibleAlbumCommentCount:
          data?.visibleAlbumCommentCount ?? RoomAlbum.defaultVisibleAlbumCommentCount,
      coverPhotoUrl: resolvedCover.isEmpty ? null : resolvedCover,
    );
  }
}
