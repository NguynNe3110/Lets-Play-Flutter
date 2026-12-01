import 'dart:async';
import 'dart:math';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../app.dart';
import 'camera_home_event.dart';
import 'camera_home_state.dart';

@Injectable()
class CameraHomeBloc extends BaseBloc<CameraHomeEvent, CameraHomeState> {
  CameraHomeBloc(
    this._getCameraHomeDataUseCase,
    this._uploadMediaUseCase,
    this._publishMomentUseCase,
    this._addMomentPlacementsUseCase,
    this._deleteMomentUseCase,
    this._togglePhotoReactionUseCase,
    this._removePlacementUseCase,
    this._getPlacementCommentsUseCase,
    this._addPlacementCommentUseCase,
    this._deletePhotoCommentUseCase,
    this._sendFriendRequestUseCase,
    this._respondFriendRequestUseCase,
    this._updateBlockStatusUseCase,
  ) : super(const CameraHomeState()) {
    on<CameraHomeInitiated>(_onInitiated, transformer: exhaustMap());
    on<CameraHomeRefreshed>(_onRefreshed, transformer: exhaustMap());
    on<CameraHomeViewModeChanged>(_onViewModeChanged);
    on<CameraSampleSceneCycled>(_onSampleSceneCycled);
    on<CameraDraftCaptured>(_onDraftCaptured);
    on<CameraDraftCaptionChanged>(_onDraftCaptionChanged);
    on<CameraDraftDestinationUpdated>(_onDraftDestinationUpdated);
    on<CameraDraftQuickFriendToggled>(_onDraftQuickFriendToggled);
    on<CameraDraftAllFriendsToggled>(_onDraftAllFriendsToggled);
    on<CameraDraftRoomToggled>(_onDraftRoomToggled);
    on<CameraDraftRetakePressed>(_onDraftRetakePressed);
    on<CameraDraftKeptPressed>(_onDraftKeptPressed);
    on<CameraDraftResumed>(_onDraftResumed);
    on<CameraMomentPublished>(_onMomentPublished, transformer: exhaustMap());
    on<FeedAxisChanged>(_onFeedAxisChanged);
    on<FeedGridToggled>(_onFeedGridToggled);
    on<FeedIndexChanged>(_onFeedIndexChanged);
    on<FeedAuthorFilterChanged>(_onFeedAuthorFilterChanged);
    on<PhotoReactionToggled>(_onPhotoReactionToggled);
    on<PlacementRemoved>(_onPlacementRemoved);
    on<MomentDeleted>(_onMomentDeleted);
    on<MomentPlacementAdded>(_onMomentPlacementAdded);
    on<FriendRequestSent>(_onFriendRequestSent);
    on<FriendRequestFeedbackCleared>(_onFriendRequestFeedbackCleared);
    on<FriendRequestResponded>(_onFriendRequestResponded);
    on<UserBlockUpdated>(_onUserBlockUpdated);
  }

  final GetCameraHomeDataUseCase _getCameraHomeDataUseCase;
  final UploadMediaUseCase _uploadMediaUseCase;
  final PublishMomentUseCase _publishMomentUseCase;
  final AddMomentPlacementsUseCase _addMomentPlacementsUseCase;
  final DeleteMomentUseCase _deleteMomentUseCase;
  final TogglePhotoReactionUseCase _togglePhotoReactionUseCase;
  final RemovePlacementUseCase _removePlacementUseCase;
  final GetPlacementCommentsUseCase _getPlacementCommentsUseCase;
  final AddPlacementCommentUseCase _addPlacementCommentUseCase;
  final DeletePhotoCommentUseCase _deletePhotoCommentUseCase;
  final SendFriendRequestUseCase _sendFriendRequestUseCase;
  final RespondFriendRequestUseCase _respondFriendRequestUseCase;
  final UpdateBlockStatusUseCase _updateBlockStatusUseCase;

  final Random _random = Random();

  Future<List<PhotoComment>> fetchPlacementComments(String placementId) async {
    List<PhotoComment> comments = const [];
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final output = await _getPlacementCommentsUseCase.execute(
          GetPlacementCommentsInput(placementId: placementId),
        );
        comments = output.comments;
      },
    );

    return comments;
  }

  Future<PhotoComment?> submitPlacementComment({
    required String placementId,
    required String text,
  }) async {
    PhotoComment? created;
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        final output = await _addPlacementCommentUseCase.execute(
          AddPlacementCommentInput(
            placementId: placementId,
            text: text,
            clientMutationId: _generateMutationId('cmt'),
          ),
        );
        created = output.comment;
      },
    );

    return created;
  }

  Future<bool> removePhotoComment(String commentId) async {
    var deleted = false;
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _deletePhotoCommentUseCase.execute(
          DeletePhotoCommentInput(commentId: commentId),
        );
        deleted = true;
      },
    );

    return deleted;
  }

  Future<void> _onInitiated(
    CameraHomeInitiated event,
    Emitter<CameraHomeState> emit,
  ) async {
    await _loadHomeData(emit, showLoadingIndicator: true);
  }

  Future<void> _onRefreshed(
    CameraHomeRefreshed event,
    Emitter<CameraHomeState> emit,
  ) async {
    await _loadHomeData(emit, showLoadingIndicator: false);
  }

  Future<void> _loadHomeData(
    Emitter<CameraHomeState> emit, {
    required bool showLoadingIndicator,
  }) async {
    if (showLoadingIndicator) {
      emit(state.copyWith(isLoading: true, errorMessage: ''));
    }

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final output = await _getCameraHomeDataUseCase.execute(
          const GetCameraHomeDataInput(),
        );
        if (emit.isDone) {
          return;
        }
        final filteredCount = state.authorFilterId == null || state.authorFilterId!.isEmpty
            ? output.feed.length
            : output.feed.where((p) => p.author.id == state.authorFilterId).length;
        final clampedIndex = filteredCount == 0
            ? 0
            : state.feedIndex.clamp(0, filteredCount - 1);

        emit(
          state.copyWith(
            isAuthenticated: output.isAuthenticated,
            account: output.account,
            feed: output.feed,
            myMoments: output.myMoments,
            friends: output.friends,
            friendRequests: output.friendRequests,
            blockedUsers: output.blockedUsers,
            myRooms: output.myRooms,
            unreadSummary: output.unreadSummary,
            feedIndex: clampedIndex,
            errorMessage: '',
          ),
        );
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(errorMessage: exceptionMessageMapper.map(exception)));
      },
      doOnEventCompleted: () async {
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(isLoading: false));
      },
    );
  }

  void _onViewModeChanged(
    CameraHomeViewModeChanged event,
    Emitter<CameraHomeState> emit,
  ) {
    emit(
      state.copyWith(
        viewMode: event.mode,
        publishErrorMessage: '',
        toastMessage: '',
      ),
    );
  }

  void _onSampleSceneCycled(
    CameraSampleSceneCycled event,
    Emitter<CameraHomeState> emit,
  ) {
    emit(state.copyWith(sampleScene: state.sampleScene.next()));
  }

  void _onDraftCaptured(
    CameraDraftCaptured event,
    Emitter<CameraHomeState> emit,
  ) {
    emit(
      state.copyWith(
        draft: CaptureDraftState(
          bytes: event.bytes,
          fileName: event.fileName,
          contentType: event.contentType ?? 'image/png',
          personalEnabled: true,
          audienceMode: PersonalAudienceMode.allFriendsSnapshot,
          selectedFriendIds: const <String>[],
          roomId: null,
        ),
        viewMode: CameraHomeViewMode.capturePreview,
        publishDone: false,
        publishErrorMessage: '',
        uploadStatusMessage: '',
      ),
    );
  }

  void _onDraftCaptionChanged(
    CameraDraftCaptionChanged event,
    Emitter<CameraHomeState> emit,
  ) {
    final draft = state.draft;
    if (draft == null || state.isUploading || draft.unknownResult) {
      return;
    }
    emit(
      state.copyWith(
        draft: draft.copyWith(
          caption: event.caption,
          pendingClientMutationId: null,
        ),
        publishErrorMessage: '',
      ),
    );
  }

  void _onDraftDestinationUpdated(
    CameraDraftDestinationUpdated event,
    Emitter<CameraHomeState> emit,
  ) {
    final draft = state.draft;
    if (draft == null || state.isUploading || draft.unknownResult) {
      return;
    }
    emit(
      state.copyWith(
        draft: draft.copyWith(
          personalEnabled: event.personalEnabled,
          audienceMode: event.audienceMode,
          selectedFriendIds: event.personalEnabled &&
                  event.audienceMode == PersonalAudienceMode.selectedFriends
              ? event.selectedFriendIds
              : const <String>[],
          roomId: event.roomId,
          pendingClientMutationId: null,
        ),
        publishErrorMessage: '',
      ),
    );
  }

  void _onDraftQuickFriendToggled(
    CameraDraftQuickFriendToggled event,
    Emitter<CameraHomeState> emit,
  ) {
    final draft = state.draft;
    if (draft == null || state.isUploading || draft.unknownResult) {
      return;
    }
    final currentSet = draft.audienceMode == PersonalAudienceMode.selectedFriends
        ? draft.selectedFriendIds.toSet()
        : <String>{};
    if (currentSet.contains(event.friendAccountId)) {
      currentSet.remove(event.friendAccountId);
    } else {
      currentSet.add(event.friendAccountId);
    }
    final nextMode = currentSet.isEmpty
        ? PersonalAudienceMode.owner
        : PersonalAudienceMode.selectedFriends;

    emit(
      state.copyWith(
        draft: draft.copyWith(
          personalEnabled: currentSet.isNotEmpty || draft.roomId == null,
          audienceMode: nextMode,
          selectedFriendIds: currentSet.toList(growable: false),
          pendingClientMutationId: null,
        ),
        publishErrorMessage: '',
      ),
    );
  }

  void _onDraftAllFriendsToggled(
    CameraDraftAllFriendsToggled event,
    Emitter<CameraHomeState> emit,
  ) {
    final draft = state.draft;
    if (draft == null || state.isUploading || draft.unknownResult) {
      return;
    }
    final wasAll = draft.personalEnabled &&
        draft.audienceMode == PersonalAudienceMode.allFriendsSnapshot;

    emit(
      state.copyWith(
        draft: draft.copyWith(
          personalEnabled: !wasAll || draft.roomId == null,
          audienceMode:
              wasAll ? PersonalAudienceMode.owner : PersonalAudienceMode.allFriendsSnapshot,
          selectedFriendIds: const <String>[],
          pendingClientMutationId: null,
        ),
        publishErrorMessage: '',
      ),
    );
  }

  void _onDraftRoomToggled(
    CameraDraftRoomToggled event,
    Emitter<CameraHomeState> emit,
  ) {
    final draft = state.draft;
    if (draft == null || state.isUploading || draft.unknownResult) {
      return;
    }
    final roomId = draft.roomId == event.roomId ? null : event.roomId;
    final hasFriendAudience = draft.personalEnabled &&
        (draft.audienceMode == PersonalAudienceMode.allFriendsSnapshot ||
            (draft.audienceMode == PersonalAudienceMode.selectedFriends &&
                draft.selectedFriendIds.isNotEmpty));

    emit(
      state.copyWith(
        draft: draft.copyWith(
          personalEnabled: hasFriendAudience || roomId == null,
          roomId: roomId,
          pendingClientMutationId: null,
        ),
        publishErrorMessage: '',
      ),
    );
  }

  void _onDraftRetakePressed(
    CameraDraftRetakePressed event,
    Emitter<CameraHomeState> emit,
  ) {
    if (state.isUploading) {
      return;
    }
    emit(
      state.copyWith(
        draft: null,
        viewMode: CameraHomeViewMode.cameraIdle,
        publishDone: false,
        publishErrorMessage: '',
        uploadStatusMessage: '',
      ),
    );
  }

  void _onDraftKeptPressed(
    CameraDraftKeptPressed event,
    Emitter<CameraHomeState> emit,
  ) {
    if (state.isUploading) {
      return;
    }
    emit(
      state.copyWith(
        viewMode: CameraHomeViewMode.cameraIdle,
        publishErrorMessage: '',
        toastMessage: 'Đã giữ ảnh nháp.',
      ),
    );
  }

  void _onDraftResumed(
    CameraDraftResumed event,
    Emitter<CameraHomeState> emit,
  ) {
    if (state.draft == null) {
      return;
    }
    emit(
      state.copyWith(
        viewMode: CameraHomeViewMode.capturePreview,
        publishErrorMessage: '',
      ),
    );
  }

  Future<void> _onMomentPublished(
    CameraMomentPublished event,
    Emitter<CameraHomeState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null || state.isUploading) {
      return;
    }
    if (!draft.personalEnabled && (draft.roomId == null || draft.roomId!.isEmpty)) {
      emit(state.copyWith(publishErrorMessage: 'Chọn ít nhất một nơi đăng ảnh.'));
      return;
    }
    if (draft.personalEnabled &&
        draft.audienceMode == PersonalAudienceMode.selectedFriends &&
        draft.selectedFriendIds.isEmpty) {
      emit(
        state.copyWith(
          publishErrorMessage: 'Hãy chọn ít nhất một người bạn, hoặc Chỉ mình tôi.',
        ),
      );
      return;
    }

    final clientMutationId =
        draft.pendingClientMutationId ?? _generateMutationId('mom');
    final activeDraft = draft.copyWith(pendingClientMutationId: clientMutationId);

    emit(
      state.copyWith(
        draft: activeDraft,
        isUploading: true,
        publishErrorMessage: '',
        uploadStatusMessage: activeDraft.uploadedMediaAssetId == null
            ? 'Đang tải ảnh lên…'
            : 'Đang kiểm tra và đăng khoảnh khắc…',
      ),
    );

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        var mediaAssetId = activeDraft.uploadedMediaAssetId;
        if (mediaAssetId == null || mediaAssetId.isEmpty) {
          final uploadOutput = await _uploadMediaUseCase.execute(
            UploadMediaInput(
              bytes: activeDraft.bytes,
              fileName: activeDraft.fileName,
              contentType: activeDraft.contentType,
              preferredRoomId: activeDraft.roomId,
            ),
          );
          mediaAssetId = uploadOutput.mediaAsset.mediaAssetId;
          if (!emit.isDone) {
            emit(
              state.copyWith(
                draft: activeDraft.copyWith(uploadedMediaAssetId: mediaAssetId),
                uploadStatusMessage: 'Đang lưu nơi đăng và người nhận…',
              ),
            );
          }
        }

        final publishOutput = await _publishMomentUseCase.execute(
          PublishMomentInput(
            clientMutationId: clientMutationId,
            mediaAssetId: mediaAssetId,
            caption: activeDraft.caption.trim().isEmpty
                ? null
                : activeDraft.caption.trim(),
            audienceMode: activeDraft.personalEnabled ? activeDraft.audienceMode : null,
            recipientAccountIds: activeDraft.personalEnabled &&
                    activeDraft.audienceMode == PersonalAudienceMode.selectedFriends
                ? activeDraft.selectedFriendIds
                : const <String>[],
            roomId: activeDraft.roomId,
          ),
        );

        if (emit.isDone) {
          return;
        }

        final placedCount = publishOutput.receipt.placements.length;
        emit(
          state.copyWith(
            isUploading: false,
            publishDone: true,
            draft: null,
            viewMode: CameraHomeViewMode.cameraIdle,
            feedIndex: 0,
            authorFilterId: null,
            isFeedGrid: false,
            uploadStatusMessage: '',
            toastMessage: 'Đã đăng thành công $placedCount nơi.',
          ),
        );

        await _loadHomeData(emit, showLoadingIndicator: false);
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }
        final isTimeout = exception is RemoteException &&
            (exception.kind == RemoteExceptionKind.timeout ||
                exception.kind == RemoteExceptionKind.noInternet ||
                exception.kind == RemoteExceptionKind.network);
        final message = exception is RemoteException && exception.httpErrorCode == 401
            ? 'Bạn cần đăng nhập hoặc tham gia một kèo để đăng ảnh lên server.'
            : exceptionMessageMapper.map(exception);

        emit(
          state.copyWith(
            isUploading: false,
            uploadStatusMessage: '',
            publishErrorMessage: message,
            draft: state.draft?.copyWith(unknownResult: isTimeout),
          ),
        );
      },
    );
  }

  void _onFeedAxisChanged(
    FeedAxisChanged event,
    Emitter<CameraHomeState> emit,
  ) {
    if (state.springAxis == event.axis) {
      return;
    }
    emit(state.copyWith(springAxis: event.axis));
  }

  void _onFeedGridToggled(
    FeedGridToggled event,
    Emitter<CameraHomeState> emit,
  ) {
    emit(state.copyWith(isFeedGrid: !state.isFeedGrid));
  }

  void _onFeedIndexChanged(
    FeedIndexChanged event,
    Emitter<CameraHomeState> emit,
  ) {
    final total = state.filteredFeed.length;
    if (total == 0) {
      return;
    }
    final clamped = event.index.clamp(0, total - 1);
    if (clamped == state.feedIndex) {
      return;
    }
    emit(state.copyWith(feedIndex: clamped));
  }

  void _onFeedAuthorFilterChanged(
    FeedAuthorFilterChanged event,
    Emitter<CameraHomeState> emit,
  ) {
    emit(
      state.copyWith(
        authorFilterId: event.authorId,
        feedIndex: 0,
      ),
    );
  }

  Future<void> _onPhotoReactionToggled(
    PhotoReactionToggled event,
    Emitter<CameraHomeState> emit,
  ) async {
    final targetIndex =
        state.feed.indexWhere((item) => item.placementId == event.placementId);
    if (targetIndex < 0) {
      return;
    }
    final target = state.feed[targetIndex];
    final isRemoving = target.myReaction == event.reaction;
    final nextDelta = isRemoving
        ? -1
        : (target.myReaction == null ? 1 : 0);
    final updatedItem = target.copyWith(
      myReaction: isRemoving ? null : event.reaction,
      reactionCount: max(0, target.reactionCount + nextDelta),
    );
    final updatedFeed = [...state.feed];
    updatedFeed[targetIndex] = updatedItem;

    emit(state.copyWith(feed: updatedFeed));

    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _togglePhotoReactionUseCase.execute(
          TogglePhotoReactionInput(
            placementId: event.placementId,
            reaction: event.reaction,
            isRemoving: isRemoving,
          ),
        );
      },
      doOnError: (_) async {
        if (emit.isDone) {
          return;
        }
        final reverted = [...state.feed];
        if (targetIndex < reverted.length) {
          reverted[targetIndex] = target;
          emit(state.copyWith(feed: reverted));
        }
      },
    );
  }

  Future<void> _onPlacementRemoved(
    PlacementRemoved event,
    Emitter<CameraHomeState> emit,
  ) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _removePlacementUseCase.execute(
          RemovePlacementInput(
            placementId: event.placementId,
            reason: event.reason,
          ),
        );
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(toastMessage: 'Đã gỡ nơi đăng ảnh.'));
        await _loadHomeData(emit, showLoadingIndicator: false);
      },
    );
  }

  Future<void> _onMomentDeleted(
    MomentDeleted event,
    Emitter<CameraHomeState> emit,
  ) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _deleteMomentUseCase.execute(
          DeleteMomentInput(momentId: event.momentId),
        );
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(toastMessage: 'Đã xóa ảnh ở mọi nơi.'));
        await _loadHomeData(emit, showLoadingIndicator: false);
      },
    );
  }

  Future<void> _onMomentPlacementAdded(
    MomentPlacementAdded event,
    Emitter<CameraHomeState> emit,
  ) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _addMomentPlacementsUseCase.execute(
          AddMomentPlacementsInput(
            momentId: event.momentId,
            clientMutationId: _generateMutationId('plc'),
            audienceMode: event.audienceMode,
            recipientAccountIds: event.recipientAccountIds,
            roomId: event.roomId,
          ),
        );
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(toastMessage: 'Đã chia sẻ thêm nơi đăng.'));
        await _loadHomeData(emit, showLoadingIndicator: false);
      },
    );
  }

  void _onFriendRequestFeedbackCleared(
    FriendRequestFeedbackCleared event,
    Emitter<CameraHomeState> emit,
  ) {
    if (state.friendRequestErrorMessage.isEmpty &&
        state.friendRequestSuccessMessage.isEmpty) {
      return;
    }
    emit(
      state.copyWith(
        friendRequestErrorMessage: '',
        friendRequestSuccessMessage: '',
      ),
    );
  }

  Future<void> _onFriendRequestSent(
    FriendRequestSent event,
    Emitter<CameraHomeState> emit,
  ) async {
    if (state.isSendingFriendRequest) {
      return;
    }
    final target = event.targetAccountId.trim();
    if (target.isEmpty) {
      emit(
        state.copyWith(
          friendRequestErrorMessage: 'Vui lòng nhập mã kết bạn.',
          friendRequestSuccessMessage: '',
        ),
      );
      return;
    }
    if (state.account != null && state.account!.id == target) {
      emit(
        state.copyWith(
          friendRequestErrorMessage:
              'Đây là mã của chính bạn. Hãy nhập mã của người bạn muốn kết bạn.',
          friendRequestSuccessMessage: '',
        ),
      );
      return;
    }
    if (state.friends.any((f) => f.accountId == target)) {
      emit(
        state.copyWith(
          friendRequestErrorMessage: 'Hai bạn đã có trong danh sách bạn bè.',
          friendRequestSuccessMessage: '',
        ),
      );
      return;
    }
    if (state.friendRequests.outgoing.any((r) => r.receiverAccountId == target)) {
      emit(
        state.copyWith(
          friendRequestErrorMessage:
              'Bạn đã gửi lời mời cho tài khoản này rồi, đang chờ đồng ý.',
          friendRequestSuccessMessage: '',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSendingFriendRequest: true,
        friendRequestErrorMessage: '',
        friendRequestSuccessMessage: '',
        toastMessage: '',
      ),
    );

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await _sendFriendRequestUseCase.execute(
          SendFriendRequestInput(targetAccountId: target),
        );
        if (emit.isDone) {
          return;
        }
        await _loadHomeData(emit, showLoadingIndicator: false);
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            isSendingFriendRequest: false,
            friendRequestErrorMessage: '',
            friendRequestSuccessMessage: 'Đã gửi lời mời kết bạn!',
            toastMessage: 'Đã gửi lời mời kết bạn.',
          ),
        );
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            isSendingFriendRequest: false,
            friendRequestSuccessMessage: '',
            friendRequestErrorMessage: _mapFriendRequestError(exception),
          ),
        );
      },
    );
  }

  String _mapFriendRequestError(AppException exception) {
    if (exception is RemoteException) {
      final serverMessage = exception.generalServerMessage?.trim();
      if (serverMessage != null && serverMessage.isNotEmpty) {
        return serverMessage;
      }
      switch (exception.httpErrorCode) {
        case 404:
          return 'Không tìm thấy tài khoản với mã này.';
        case 409:
          return 'Lời mời kết bạn đã tồn tại hoặc hai bạn đã là bạn bè.';
        case 401:
          return 'Bạn cần đăng nhập để gửi lời mời kết bạn.';
        case 400:
        case 422:
          return 'Mã kết bạn không hợp lệ.';
      }
    }

    return exceptionMessageMapper.map(exception);
  }

  Future<void> _onFriendRequestResponded(
    FriendRequestResponded event,
    Emitter<CameraHomeState> emit,
  ) async {
    if (state.isRespondingFriendRequest) {
      return;
    }
    emit(
      state.copyWith(
        isRespondingFriendRequest: true,
        friendRequestErrorMessage: '',
        toastMessage: '',
      ),
    );

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await _respondFriendRequestUseCase.execute(
          RespondFriendRequestInput(
            requestId: event.requestId,
            accept: event.accept,
          ),
        );
        if (emit.isDone) {
          return;
        }
        await _loadHomeData(emit, showLoadingIndicator: false);
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            isRespondingFriendRequest: false,
            toastMessage: event.accept ? 'Đã kết bạn.' : 'Đã từ chối lời mời.',
          ),
        );
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            isRespondingFriendRequest: false,
            friendRequestErrorMessage: _mapFriendRequestError(exception),
          ),
        );
      },
    );
  }

  Future<void> _onUserBlockUpdated(
    UserBlockUpdated event,
    Emitter<CameraHomeState> emit,
  ) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _updateBlockStatusUseCase.execute(
          UpdateBlockStatusInput(
            userId: event.userId,
            block: event.block,
          ),
        );
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            toastMessage: event.block ? 'Đã chặn người dùng.' : 'Đã bỏ chặn.',
          ),
        );
        await _loadHomeData(emit, showLoadingIndicator: false);
      },
    );
  }

  String _generateMutationId(String prefix) {
    final nowMs = DateTime.now().microsecondsSinceEpoch;
    final salt = _random.nextInt(999999);

    return '$prefix-$nowMs-$salt';
  }
}
