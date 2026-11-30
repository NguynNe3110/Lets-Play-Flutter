import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'room_preview_state.freezed.dart';

@freezed
abstract class RoomPreviewState extends BaseBlocState with _$RoomPreviewState {
  const RoomPreviewState._();

  const factory RoomPreviewState({
    @Default(RoomPreviewState.defaultInviteCode) String inviteCode,
    @Default(RoomPreviewState.defaultDisplayName) String displayName,
    @Default(RoomPreviewState.defaultRoomPreview) RoomPreview? roomPreview,
    @Default(RoomPreviewState.defaultOnPageError) String onPageError,
    @Default(RoomPreviewState.defaultIsSubmitting) bool isSubmitting,
    @Default(RoomPreviewState.defaultIsJoining) bool isJoining,
  }) = _RoomPreviewState;

  static const defaultInviteCode = '';
  static const defaultDisplayName = 'Mình';
  static const RoomPreview? defaultRoomPreview = null;
  static const defaultOnPageError = '';
  static const defaultIsSubmitting = false;
  static const defaultIsJoining = false;
}
