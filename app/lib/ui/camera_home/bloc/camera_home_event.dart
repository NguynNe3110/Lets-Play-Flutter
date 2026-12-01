import 'dart:typed_data';

import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';
import 'camera_home_state.dart';

part 'camera_home_event.freezed.dart';

abstract class CameraHomeEvent extends BaseBlocEvent {
  const CameraHomeEvent();
}

@freezed
abstract class CameraHomeInitiated extends CameraHomeEvent with _$CameraHomeInitiated {
  const CameraHomeInitiated._();

  const factory CameraHomeInitiated({
    String? preferredRoomId,
  }) = _CameraHomeInitiated;
}

@freezed
abstract class CameraHomeRefreshed extends CameraHomeEvent with _$CameraHomeRefreshed {
  const CameraHomeRefreshed._();

  const factory CameraHomeRefreshed() = _CameraHomeRefreshed;
}

@freezed
abstract class CameraHomeViewModeChanged extends CameraHomeEvent
    with _$CameraHomeViewModeChanged {
  const CameraHomeViewModeChanged._();

  const factory CameraHomeViewModeChanged({
    required CameraHomeViewMode mode,
  }) = _CameraHomeViewModeChanged;
}

@freezed
abstract class CameraSampleSceneCycled extends CameraHomeEvent
    with _$CameraSampleSceneCycled {
  const CameraSampleSceneCycled._();

  const factory CameraSampleSceneCycled() = _CameraSampleSceneCycled;
}

@freezed
abstract class CameraDraftCaptured extends CameraHomeEvent with _$CameraDraftCaptured {
  const CameraDraftCaptured._();

  const factory CameraDraftCaptured({
    required Uint8List bytes,
    required String fileName,
    String? contentType,
  }) = _CameraDraftCaptured;
}

@freezed
abstract class CameraDraftCaptionChanged extends CameraHomeEvent
    with _$CameraDraftCaptionChanged {
  const CameraDraftCaptionChanged._();

  const factory CameraDraftCaptionChanged({
    required String caption,
  }) = _CameraDraftCaptionChanged;
}

@freezed
abstract class CameraDraftDestinationUpdated extends CameraHomeEvent
    with _$CameraDraftDestinationUpdated {
  const CameraDraftDestinationUpdated._();

  const factory CameraDraftDestinationUpdated({
    required bool personalEnabled,
    required PersonalAudienceMode audienceMode,
    @Default(<String>[]) List<String> selectedFriendIds,
    String? roomId,
  }) = _CameraDraftDestinationUpdated;
}

@freezed
abstract class CameraDraftQuickFriendToggled extends CameraHomeEvent
    with _$CameraDraftQuickFriendToggled {
  const CameraDraftQuickFriendToggled._();

  const factory CameraDraftQuickFriendToggled({
    required String friendAccountId,
  }) = _CameraDraftQuickFriendToggled;
}

@freezed
abstract class CameraDraftAllFriendsToggled extends CameraHomeEvent
    with _$CameraDraftAllFriendsToggled {
  const CameraDraftAllFriendsToggled._();

  const factory CameraDraftAllFriendsToggled() = _CameraDraftAllFriendsToggled;
}

@freezed
abstract class CameraDraftRoomToggled extends CameraHomeEvent with _$CameraDraftRoomToggled {
  const CameraDraftRoomToggled._();

  const factory CameraDraftRoomToggled({required String roomId}) = _CameraDraftRoomToggled;
}

@freezed
abstract class CameraDraftRetakePressed extends CameraHomeEvent
    with _$CameraDraftRetakePressed {
  const CameraDraftRetakePressed._();

  const factory CameraDraftRetakePressed() = _CameraDraftRetakePressed;
}

@freezed
abstract class CameraDraftKeptPressed extends CameraHomeEvent with _$CameraDraftKeptPressed {
  const CameraDraftKeptPressed._();

  const factory CameraDraftKeptPressed() = _CameraDraftKeptPressed;
}

@freezed
abstract class CameraDraftResumed extends CameraHomeEvent with _$CameraDraftResumed {
  const CameraDraftResumed._();

  const factory CameraDraftResumed() = _CameraDraftResumed;
}

@freezed
abstract class CameraMomentPublished extends CameraHomeEvent with _$CameraMomentPublished {
  const CameraMomentPublished._();

  const factory CameraMomentPublished() = _CameraMomentPublished;
}

@freezed
abstract class FeedAxisChanged extends CameraHomeEvent with _$FeedAxisChanged {
  const FeedAxisChanged._();

  const factory FeedAxisChanged({
    required SpringAxis axis,
  }) = _FeedAxisChanged;
}

@freezed
abstract class FeedGridToggled extends CameraHomeEvent with _$FeedGridToggled {
  const FeedGridToggled._();

  const factory FeedGridToggled() = _FeedGridToggled;
}

@freezed
abstract class FeedIndexChanged extends CameraHomeEvent with _$FeedIndexChanged {
  const FeedIndexChanged._();

  const factory FeedIndexChanged({
    required int index,
  }) = _FeedIndexChanged;
}

@freezed
abstract class FeedAuthorFilterChanged extends CameraHomeEvent
    with _$FeedAuthorFilterChanged {
  const FeedAuthorFilterChanged._();

  const factory FeedAuthorFilterChanged({
    String? authorId,
  }) = _FeedAuthorFilterChanged;
}

@freezed
abstract class PhotoReactionToggled extends CameraHomeEvent with _$PhotoReactionToggled {
  const PhotoReactionToggled._();

  const factory PhotoReactionToggled({
    required String placementId,
    required PhotoReaction reaction,
  }) = _PhotoReactionToggled;
}

@freezed
abstract class PlacementRemoved extends CameraHomeEvent with _$PlacementRemoved {
  const PlacementRemoved._();

  const factory PlacementRemoved({
    required String placementId,
    String? reason,
  }) = _PlacementRemoved;
}

@freezed
abstract class MomentDeleted extends CameraHomeEvent with _$MomentDeleted {
  const MomentDeleted._();

  const factory MomentDeleted({
    required String momentId,
  }) = _MomentDeleted;
}

@freezed
abstract class MomentPlacementAdded extends CameraHomeEvent with _$MomentPlacementAdded {
  const MomentPlacementAdded._();

  const factory MomentPlacementAdded({
    required String momentId,
    PersonalAudienceMode? audienceMode,
    @Default(<String>[]) List<String> recipientAccountIds,
    String? roomId,
  }) = _MomentPlacementAdded;
}

@freezed
abstract class FriendRequestSent extends CameraHomeEvent with _$FriendRequestSent {
  const FriendRequestSent._();

  const factory FriendRequestSent({
    required String targetAccountId,
  }) = _FriendRequestSent;
}

@freezed
abstract class FriendRequestFeedbackCleared extends CameraHomeEvent
    with _$FriendRequestFeedbackCleared {
  const FriendRequestFeedbackCleared._();

  const factory FriendRequestFeedbackCleared() = _FriendRequestFeedbackCleared;
}

@freezed
abstract class FriendRequestResponded extends CameraHomeEvent
    with _$FriendRequestResponded {
  const FriendRequestResponded._();

  const factory FriendRequestResponded({
    required String requestId,
    required bool accept,
  }) = _FriendRequestResponded;
}

@freezed
abstract class UserBlockUpdated extends CameraHomeEvent with _$UserBlockUpdated {
  const UserBlockUpdated._();

  const factory UserBlockUpdated({
    required String userId,
    required bool block,
  }) = _UserBlockUpdated;
}
