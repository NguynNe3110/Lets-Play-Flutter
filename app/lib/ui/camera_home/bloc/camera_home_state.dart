import 'dart:typed_data';

import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';
import '../camera_device_helper.dart';

part 'camera_home_state.freezed.dart';

enum CameraHomeViewMode {
  cameraIdle,
  capturePreview,
  feed,
}

enum SpringAxis {
  x,
  y,
}

@freezed
abstract class CaptureDraftState with _$CaptureDraftState {
  const CaptureDraftState._();

  const factory CaptureDraftState({
    required Uint8List bytes,
    required String fileName,
    @Default('image/png') String contentType,
    @Default('') String caption,
    @Default(true) bool personalEnabled,
    @Default(PersonalAudienceMode.allFriendsSnapshot) PersonalAudienceMode audienceMode,
    @Default(<String>[]) List<String> selectedFriendIds,
    String? roomId,
    String? uploadedMediaAssetId,
    String? pendingClientMutationId,
    @Default(false) bool unknownResult,
  }) = _CaptureDraftState;
}

@freezed
abstract class CameraHomeState extends BaseBlocState with _$CameraHomeState {
  const CameraHomeState._();

  const factory CameraHomeState({
    @Default(false) bool isLoading,
    @Default(false) bool isAuthenticated,
    Account? account,
    @Default(CameraHomeViewMode.cameraIdle) CameraHomeViewMode viewMode,
    @Default(CameraSampleScene.cafe) CameraSampleScene sampleScene,
    CaptureDraftState? draft,
    @Default(false) bool isUploading,
    @Default(false) bool publishDone,
    @Default('') String uploadStatusMessage,
    @Default('') String publishErrorMessage,
    @Default(<PhotoPlacement>[]) List<PhotoPlacement> feed,
    @Default(<Moment>[]) List<Moment> myMoments,
    @Default(<Friend>[]) List<Friend> friends,
    @Default(FriendRequests()) FriendRequests friendRequests,
    @Default(<BlockedUser>[]) List<BlockedUser> blockedUsers,
    @Default(<MyRoom>[]) List<MyRoom> myRooms,
    @Default(UnreadSummary()) UnreadSummary unreadSummary,
    @Default(SpringAxis.x) SpringAxis springAxis,
    @Default(false) bool isFeedGrid,
    @Default(0) int feedIndex,
    String? authorFilterId,
    @Default('') String errorMessage,
    @Default('') String toastMessage,
    @Default(false) bool isSendingFriendRequest,
    @Default(false) bool isRespondingFriendRequest,
    @Default('') String friendRequestErrorMessage,
    @Default('') String friendRequestSuccessMessage,
  }) = _CameraHomeState;

  List<PhotoPlacement> get filteredFeed {
    if (authorFilterId == null || authorFilterId!.isEmpty) {
      return feed;
    }

    return feed.where((p) => p.author.id == authorFilterId).toList(growable: false);
  }
}
