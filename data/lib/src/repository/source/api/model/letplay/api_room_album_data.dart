import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_room_album_data.freezed.dart';
part 'api_room_album_data.g.dart';

@freezed
abstract class ApiRoomAlbumData with _$ApiRoomAlbumData {
  const ApiRoomAlbumData._();

  const factory ApiRoomAlbumData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'policyMode') String? policyMode,
    @JsonKey(name: 'windowHours') int? windowHours,
    @JsonKey(name: 'endedAt') String? endedAt,
    @JsonKey(name: 'deadlineAt') String? deadlineAt,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'effectiveWriteState') String? effectiveWriteState,
    @JsonKey(name: 'readOnlyReason') String? readOnlyReason,
    @JsonKey(name: 'visiblePhotoCount') int? visiblePhotoCount,
    @JsonKey(name: 'visibleAlbumCommentCount') int? visibleAlbumCommentCount,
    @JsonKey(name: 'coverPhotoUrl') String? coverPhotoUrl,
  }) = _ApiRoomAlbumData;

  factory ApiRoomAlbumData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomAlbumDataFromJson(json);
}
