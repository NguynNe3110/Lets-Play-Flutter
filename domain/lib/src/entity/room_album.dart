import 'package:freezed_annotation/freezed_annotation.dart';

import 'enum/lets_play_enum.dart';

part 'room_album.freezed.dart';

@freezed
abstract class RoomAlbum with _$RoomAlbum {
  const factory RoomAlbum({
    @Default(RoomAlbum.defaultId) String id,
    @Default(RoomAlbum.defaultRoomId) String roomId,
    @Default(RoomAlbum.defaultPolicyMode) AlbumPolicyMode policyMode,
    @Default(RoomAlbum.defaultWindowHours) int? windowHours,
    @Default(RoomAlbum.defaultEndedAt) DateTime? endedAt,
    @Default(RoomAlbum.defaultDeadlineAt) DateTime? deadlineAt,
    @Default(RoomAlbum.defaultRevision) int revision,
    @Default(RoomAlbum.defaultEffectiveWriteState) AlbumWriteState effectiveWriteState,
    @Default(RoomAlbum.defaultReadOnlyReason) String? readOnlyReason,
    @Default(RoomAlbum.defaultVisiblePhotoCount) int visiblePhotoCount,
    @Default(RoomAlbum.defaultVisibleAlbumCommentCount) int visibleAlbumCommentCount,
    @Default(RoomAlbum.defaultCoverPhotoUrl) String? coverPhotoUrl,
  }) = _RoomAlbum;

  static const defaultId = '';
  static const defaultRoomId = '';
  static const defaultPolicyMode = AlbumPolicyMode.unknown;
  static const int? defaultWindowHours = null;
  static const DateTime? defaultEndedAt = null;
  static const DateTime? defaultDeadlineAt = null;
  static const defaultRevision = 0;
  static const defaultEffectiveWriteState = AlbumWriteState.unknown;
  static const String? defaultReadOnlyReason = null;
  static const defaultVisiblePhotoCount = 0;
  static const defaultVisibleAlbumCommentCount = 0;
  static const String? defaultCoverPhotoUrl = null;
}
