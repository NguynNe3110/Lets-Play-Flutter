import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'room_preview_event.freezed.dart';

abstract class RoomPreviewEvent extends BaseBlocEvent {
  const RoomPreviewEvent();
}

@freezed
abstract class RoomInviteCodeChanged extends RoomPreviewEvent with _$RoomInviteCodeChanged {
  const RoomInviteCodeChanged._();

  const factory RoomInviteCodeChanged({
    required String inviteCode,
  }) = _RoomInviteCodeChanged;
}

@freezed
abstract class RoomPreviewButtonPressed extends RoomPreviewEvent with _$RoomPreviewButtonPressed {
  const RoomPreviewButtonPressed._();

  const factory RoomPreviewButtonPressed() = _RoomPreviewButtonPressed;
}