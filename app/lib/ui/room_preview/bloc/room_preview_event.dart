import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'room_preview_event.freezed.dart';

abstract class RoomPreviewEvent extends BaseBlocEvent {
  const RoomPreviewEvent();
}

@freezed
abstract class RoomPreviewInitiated extends RoomPreviewEvent with _$RoomPreviewInitiated {
  const RoomPreviewInitiated._();

  const factory RoomPreviewInitiated({
    String? initialInviteCode,
  }) = _RoomPreviewInitiated;
}

@freezed
abstract class RoomInviteCodeChanged extends RoomPreviewEvent with _$RoomInviteCodeChanged {
  const RoomInviteCodeChanged._();

  const factory RoomInviteCodeChanged({
    required String inviteCode,
  }) = _RoomInviteCodeChanged;
}

@freezed
abstract class RoomJoinDisplayNameChanged extends RoomPreviewEvent
    with _$RoomJoinDisplayNameChanged {
  const RoomJoinDisplayNameChanged._();

  const factory RoomJoinDisplayNameChanged({
    required String displayName,
  }) = _RoomJoinDisplayNameChanged;
}

@freezed
abstract class RoomPreviewButtonPressed extends RoomPreviewEvent with _$RoomPreviewButtonPressed {
  const RoomPreviewButtonPressed._();

  const factory RoomPreviewButtonPressed() = _RoomPreviewButtonPressed;
}

@freezed
abstract class RoomJoinButtonPressed extends RoomPreviewEvent with _$RoomJoinButtonPressed {
  const RoomJoinButtonPressed._();

  const factory RoomJoinButtonPressed() = _RoomJoinButtonPressed;
}
