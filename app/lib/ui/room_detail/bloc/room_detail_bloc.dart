import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../base/bloc/base_bloc.dart';
import 'room_detail_event.dart';
import 'room_detail_state.dart';

@Injectable()
class RoomDetailBloc extends BaseBloc<RoomDetailEvent, RoomDetailState> {
  RoomDetailBloc(
    this._getRoomUseCase,
    this._getRoomCollaborationUseCase,
    this._getRoomExpensesUseCase,
    this._getRoomAlbumUseCase,
    this._getAlbumPhotosUseCase,
    this._getAlbumCommentsUseCase,
    this._getCalendarLinkUseCase,
    this._watchRoomEventsUseCase,
    this._createProposalUseCase,
    this._updateProposalUseCase,
    this._deleteProposalUseCase,
    this._setMyProposalVoteUseCase,
    this._addProposalCommentUseCase,
    this._updateItineraryUseCase,
    this._changeRoomPhaseUseCase,
    this._updateProposalCompletionUseCase,
    this._updateRoomPlanUseCase,
    this._addAvailabilitySlotsUseCase,
    this._updateMyAvailabilityUseCase,
    this._addAvailabilityCommentUseCase,
    this._selectAvailabilitySlotUseCase,
    this._updateAttendanceUseCase,
    this._updateRideUseCase,
    this._updatePreferencesUseCase,
    this._saveCalendarLinkUseCase,
    this._createExpenseUseCase,
    this._updateExpenseUseCase,
    this._deleteExpenseUseCase,
    this._createSettlementUseCase,
    this._updateSettlementStatusUseCase,
    this._updateAlbumPolicyUseCase,
    this._togglePhotoReactionUseCase,
    this._getPlacementCommentsUseCase,
    this._addPlacementCommentUseCase,
    this._deletePhotoCommentUseCase,
    this._removePlacementUseCase,
    this._addAlbumCommentUseCase,
    this._deleteAlbumCommentUseCase,
    this._getMyMomentsUseCase,
    this._addMomentPlacementsUseCase,
    this._claimRoomUseCase,
    this._leaveRoomUseCase,
    this._removeRoomMemberUseCase,
    this._endRoomUseCase,
    this._reopenRoomUseCase,
    this._isLoggedInUseCase,
  ) : super(const RoomDetailState()) {
    on<RoomDetailInitiated>(_onInitiated, transformer: exhaustMap());
    on<RoomDetailRefreshed>(_onRefreshed, transformer: exhaustMap());
    on<RoomDetailTabChanged>(_onTabChanged);
    on<RoomPlanSubTabChanged>(_onPlanSubTabChanged);
    on<RoomProposalSaved>(_onProposalSaved);
    on<RoomProposalDeleted>(_onProposalDeleted);
    on<RoomProposalVoted>(_onProposalVoted);
    on<RoomProposalCommentAdded>(_onProposalCommentAdded);
    on<RoomProposalCompletionToggled>(_onProposalCompletionToggled);
    on<RoomDraftOrderToggled>(_onDraftOrderToggled);
    on<RoomDraftOrderMoved>(_onDraftOrderMoved);
    on<RoomItineraryPublished>(_onItineraryPublished);
    on<RoomNotesUpdated>(_onNotesUpdated);
    on<RoomAvailabilitySlotAdded>(_onAvailabilitySlotAdded);
    on<RoomMyAvailabilityToggled>(_onMyAvailabilityToggled);
    on<RoomAvailabilityCommentAdded>(_onAvailabilityCommentAdded);
    on<RoomAvailabilitySlotSelected>(_onAvailabilitySlotSelected);
    on<RoomAttendanceUpdated>(_onAttendanceUpdated);
    on<RoomRideUpdated>(_onRideUpdated);
    on<RoomPreferencesUpdated>(_onPreferencesUpdated);
    on<RoomCalendarLinkSaved>(_onCalendarLinkSaved);
    on<RoomExpenseSaved>(_onExpenseSaved);
    on<RoomExpenseDeleted>(_onExpenseDeleted);
    on<RoomSettlementCreated>(_onSettlementCreated);
    on<RoomSettlementStatusUpdated>(_onSettlementStatusUpdated);
    on<RoomAlbumPolicyUpdated>(_onAlbumPolicyUpdated);
    on<RoomAlbumFiltersChanged>(_onAlbumFiltersChanged);
    on<RoomPhotoReactionToggled>(_onPhotoReactionToggled);
    on<RoomPhotoCommentsRequested>(_onPhotoCommentsRequested);
    on<RoomPhotoCommentAdded>(_onPhotoCommentAdded);
    on<RoomPhotoCommentDeleted>(_onPhotoCommentDeleted);
    on<RoomPlacementRemoved>(_onPlacementRemoved);
    on<RoomAlbumCommentAdded>(_onAlbumCommentAdded);
    on<RoomAlbumCommentDeleted>(_onAlbumCommentDeleted);
    on<RoomMomentLibraryRequested>(_onMomentLibraryRequested);
    on<RoomMomentAttached>(_onMomentAttached);
    on<RoomClaimed>(_onRoomClaimed);
    on<RoomLeft>(_onRoomLeft);
    on<RoomMemberRemoved>(_onMemberRemoved);
    on<RoomEnded>(_onRoomEnded);
    on<RoomReopened>(_onRoomReopened);
    on<RoomSseEventReceived>(_onSseEventReceived);
    on<RoomDetailFeedbackCleared>(_onFeedbackCleared);
  }

  final GetRoomUseCase _getRoomUseCase;
  final GetRoomCollaborationUseCase _getRoomCollaborationUseCase;
  final GetRoomExpensesUseCase _getRoomExpensesUseCase;
  final GetRoomAlbumUseCase _getRoomAlbumUseCase;
  final GetAlbumPhotosUseCase _getAlbumPhotosUseCase;
  final GetAlbumCommentsUseCase _getAlbumCommentsUseCase;
  final GetCalendarLinkUseCase _getCalendarLinkUseCase;
  final WatchRoomEventsUseCase _watchRoomEventsUseCase;
  final CreateProposalUseCase _createProposalUseCase;
  final UpdateProposalUseCase _updateProposalUseCase;
  final DeleteProposalUseCase _deleteProposalUseCase;
  final SetMyProposalVoteUseCase _setMyProposalVoteUseCase;
  final AddProposalCommentUseCase _addProposalCommentUseCase;
  final UpdateItineraryUseCase _updateItineraryUseCase;
  final ChangeRoomPhaseUseCase _changeRoomPhaseUseCase;
  final UpdateProposalCompletionUseCase _updateProposalCompletionUseCase;
  final UpdateRoomPlanUseCase _updateRoomPlanUseCase;
  final AddAvailabilitySlotsUseCase _addAvailabilitySlotsUseCase;
  final UpdateMyAvailabilityUseCase _updateMyAvailabilityUseCase;
  final AddAvailabilityCommentUseCase _addAvailabilityCommentUseCase;
  final SelectAvailabilitySlotUseCase _selectAvailabilitySlotUseCase;
  final UpdateAttendanceUseCase _updateAttendanceUseCase;
  final UpdateRideUseCase _updateRideUseCase;
  final UpdatePreferencesUseCase _updatePreferencesUseCase;
  final SaveCalendarLinkUseCase _saveCalendarLinkUseCase;
  final CreateExpenseUseCase _createExpenseUseCase;
  final UpdateExpenseUseCase _updateExpenseUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;
  final CreateSettlementUseCase _createSettlementUseCase;
  final UpdateSettlementStatusUseCase _updateSettlementStatusUseCase;
  final UpdateAlbumPolicyUseCase _updateAlbumPolicyUseCase;
  final TogglePhotoReactionUseCase _togglePhotoReactionUseCase;
  final GetPlacementCommentsUseCase _getPlacementCommentsUseCase;
  final AddPlacementCommentUseCase _addPlacementCommentUseCase;
  final DeletePhotoCommentUseCase _deletePhotoCommentUseCase;
  final RemovePlacementUseCase _removePlacementUseCase;
  final AddAlbumCommentUseCase _addAlbumCommentUseCase;
  final DeleteAlbumCommentUseCase _deleteAlbumCommentUseCase;
  final GetMyMomentsUseCase _getMyMomentsUseCase;
  final AddMomentPlacementsUseCase _addMomentPlacementsUseCase;
  final ClaimRoomUseCase _claimRoomUseCase;
  final LeaveRoomUseCase _leaveRoomUseCase;
  final RemoveRoomMemberUseCase _removeRoomMemberUseCase;
  final EndRoomUseCase _endRoomUseCase;
  final ReopenRoomUseCase _reopenRoomUseCase;
  final IsLoggedInUseCase _isLoggedInUseCase;

  StreamSubscription<RoomEvent>? _sseSubscription;
  int _photoCommentsRequest = 0;

  @override
  Future<void> close() async {
    await _sseSubscription?.cancel();
    return super.close();
  }

  Future<void> _onInitiated(
    RoomDetailInitiated event,
    Emitter<RoomDetailState> emit,
  ) async {
    final initialTab = _parseTab(event.initialTab);
    final isLoggedInResult = runCatching<IsLoggedInOutput>(
      action: () => _isLoggedInUseCase.execute(const IsLoggedInInput()),
    );
    final isLoggedIn = isLoggedInResult.when(
      success: (out) => out.isLoggedIn,
      failure: (_) => false,
    );
    emit(
      state.copyWith(
        roomId: event.roomId,
        activeTab: initialTab,
        isLoggedIn: isLoggedIn,
        isLoading: true,
        errorMessage: '',
      ),
    );

    await _loadAll(event.roomId, emit, setInitialSubTab: true);
    _startSse(event.roomId, state.room?.revision);
  }

  Future<void> _onRefreshed(
    RoomDetailRefreshed event,
    Emitter<RoomDetailState> emit,
  ) async {
    if (state.roomId.isEmpty) {
      return;
    }
    emit(state.copyWith(errorMessage: ''));
    await _loadAll(state.roomId, emit);
  }

  RoomDetailTab _parseTab(String? raw) {
    switch (raw) {
      case 'ideas':
        return RoomDetailTab.ideas;
      case 'schedule':
        return RoomDetailTab.schedule;
      case 'money':
        return RoomDetailTab.money;
      case 'album':
        return RoomDetailTab.album;
      case 'members':
        return RoomDetailTab.members;
      default:
        return RoomDetailTab.plan;
    }
  }

  void _startSse(String roomId, int? lastRevision) {
    _sseSubscription?.cancel();
    _sseSubscription = _watchRoomEventsUseCase
        .execute(WatchRoomEventsInput(roomId: roomId, lastKnownRevision: lastRevision))
        .listen(
          (event) {
            if (!isClosed) {
              add(RoomSseEventReceived(event: event));
            }
          },
          onError: (_) {
            // Keep UI functional even if SSE drops.
          },
        );
  }

  Future<void> _loadAll(
    String roomId,
    Emitter<RoomDetailState> emit, {
    bool setInitialSubTab = false,
  }) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final roomOut = await _getRoomUseCase.execute(GetRoomInput(roomId: roomId));
        final room = roomOut.room;

        RoomCollaboration? collaboration = state.collaboration;
        RoomExpenses? expenses = state.expenses;
        CalendarLink? calendarLink = state.calendarLink;
        RoomAlbum? album = state.album;
        var albumPhotos = state.albumPhotos;
        var albumComments = state.albumComments;

        await Future.wait([
          () async {
            try {
              collaboration = (await _getRoomCollaborationUseCase.execute(
                GetRoomCollaborationInput(roomId: roomId),
              ))
                  .collaboration;
            } catch (_) {}
          }(),
          () async {
            try {
              expenses = (await _getRoomExpensesUseCase.execute(
                GetRoomExpensesInput(roomId: roomId),
              ))
                  .expenses;
            } catch (_) {}
          }(),
          () async {
            try {
              calendarLink = (await _getCalendarLinkUseCase.execute(
                GetCalendarLinkInput(roomId: roomId),
              ))
                  .calendarLink;
            } catch (_) {}
          }(),
          () async {
            try {
              album = (await _getRoomAlbumUseCase.execute(
                GetRoomAlbumInput(roomId: roomId),
              ))
                  .album;
              if (album != null && album!.id.isNotEmpty) {
                final results = await Future.wait([
                  _getAlbumPhotosUseCase.execute(GetAlbumPhotosInput(albumId: album!.id)),
                  _getAlbumCommentsUseCase.execute(GetAlbumCommentsInput(albumId: album!.id)),
                ]);
                albumPhotos = (results[0] as GetAlbumPhotosOutput).photos;
                albumComments = (results[1] as GetAlbumCommentsOutput).comments;
              }
            } catch (_) {}
          }(),
        ]);

        if (emit.isDone) {
          return;
        }

        final hasFinalizedPlan =
            room.phase == RoomPhase.finalized || room.selectedProposalIds.isNotEmpty;
        final nextSubTab = setInitialSubTab
            ? (hasFinalizedPlan ? RoomPlanSubTab.timeline : RoomPlanSubTab.ideas)
            : state.planSubTab;

        final validDraftIds = state.draftOrderIds.isNotEmpty
            ? state.draftOrderIds
                .where((id) => room.proposals.any((p) => p.id == id))
                .toList(growable: false)
            : (room.selectedProposalIds.isNotEmpty
                ? room.selectedProposalIds
                : room.proposals.map((p) => p.id).toList(growable: false));

        emit(
          state.copyWith(
            room: room,
            collaboration: collaboration,
            expenses: expenses,
            calendarLink: calendarLink,
            album: album,
            albumPhotos: albumPhotos,
            albumComments: albumComments,
            planSubTab: nextSubTab,
            draftOrderIds: validDraftIds,
            onlineMembershipIds: room.members
                .where((m) => m.online)
                .map((m) => m.id)
                .toList(growable: false),
          ),
        );
      },
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(errorMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false));
        }
      },
    );
  }

  void _onTabChanged(RoomDetailTabChanged event, Emitter<RoomDetailState> emit) {
    emit(state.copyWith(activeTab: event.tab));
  }

  void _onPlanSubTabChanged(RoomPlanSubTabChanged event, Emitter<RoomDetailState> emit) {
    emit(state.copyWith(planSubTab: event.subTab));
  }

  Future<void> _onProposalSaved(
    RoomProposalSaved event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final Room room;
        if (event.proposalId != null && event.proposalId!.isNotEmpty) {
          room = (await _updateProposalUseCase.execute(
            UpdateProposalInput(
              roomId: state.roomId,
              proposalId: event.proposalId!,
              title: event.title,
              description: event.description,
              location: event.location,
              estimatedCostPerPerson: event.estimatedCostPerPerson,
            ),
          ))
              .room;
        } else {
          room = (await _createProposalUseCase.execute(
            CreateProposalInput(
              roomId: state.roomId,
              title: event.title,
              description: event.description,
              location: event.location,
              estimatedCostPerPerson: event.estimatedCostPerPerson,
            ),
          ))
              .room;
        }
        if (!emit.isDone) {
          emit(
            state.copyWith(
              room: room,
              toastMessage: event.proposalId == null ? 'Đã thêm đề xuất.' : 'Đã cập nhật đề xuất.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onProposalDeleted(
    RoomProposalDeleted event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _deleteProposalUseCase.execute(
          DeleteProposalInput(roomId: state.roomId, proposalId: event.proposalId),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã xóa đề xuất.'));
        }
      },
    );
  }

  Future<void> _onProposalVoted(
    RoomProposalVoted event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _setMyProposalVoteUseCase.execute(
          SetMyProposalVoteInput(
            roomId: state.roomId,
            proposalId: event.proposalId,
            value: event.value,
          ),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã lưu bình chọn.'));
        }
      },
    );
  }

  Future<void> _onProposalCommentAdded(
    RoomProposalCommentAdded event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _addProposalCommentUseCase.execute(
          AddProposalCommentInput(
            roomId: state.roomId,
            proposalId: event.proposalId,
            content: event.content,
          ),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã gửi ý kiến ẩn danh.'));
        }
      },
    );
  }

  Future<void> _onProposalCompletionToggled(
    RoomProposalCompletionToggled event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _updateProposalCompletionUseCase.execute(
          UpdateProposalCompletionInput(
            roomId: state.roomId,
            proposalId: event.proposalId,
            completed: event.completed,
          ),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              room: out.room,
              toastMessage: event.completed ? 'Đã đánh dấu hoàn thành.' : 'Đã hoàn tác.',
            ),
          );
        }
      },
    );
  }

  void _onDraftOrderToggled(
    RoomDraftOrderToggled event,
    Emitter<RoomDetailState> emit,
  ) {
    final next = [...state.draftOrderIds];
    if (next.contains(event.proposalId)) {
      next.remove(event.proposalId);
    } else {
      next.add(event.proposalId);
    }
    emit(state.copyWith(draftOrderIds: next));
  }

  void _onDraftOrderMoved(
    RoomDraftOrderMoved event,
    Emitter<RoomDetailState> emit,
  ) {
    final next = [...state.draftOrderIds];
    final target = event.index + event.delta;
    if (event.index < 0 ||
        event.index >= next.length ||
        target < 0 ||
        target >= next.length) {
      return;
    }
    final item = next.removeAt(event.index);
    next.insert(target, item);
    emit(state.copyWith(draftOrderIds: next));
  }

  Future<void> _onItineraryPublished(
    RoomItineraryPublished event,
    Emitter<RoomDetailState> emit,
  ) async {
    if (state.draftOrderIds.isEmpty) {
      emit(state.copyWith(toastMessage: 'Chọn ít nhất một hoạt động vào lịch.'));

      return;
    }
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _updateItineraryUseCase.execute(
          UpdateItineraryInput(
            roomId: state.roomId,
            selectedProposalIds: state.draftOrderIds,
          ),
        );
        var updatedRoom = (await _changeRoomPhaseUseCase.execute(
          ChangeRoomPhaseInput(
            roomId: state.roomId,
            phase: RoomPhase.finalized,
            selectedProposalId: state.draftOrderIds.first,
          ),
        ))
            .room;
        if ((event.eventTime != null && event.eventTime!.isNotEmpty) ||
            (event.notes != null && event.notes!.trim().isNotEmpty)) {
          updatedRoom = (await _updateRoomPlanUseCase.execute(
            UpdateRoomPlanInput(
              roomId: state.roomId,
              eventTime: event.eventTime?.isEmpty ?? true ? null : event.eventTime,
              notes: event.notes?.trim().isEmpty ?? true ? null : event.notes?.trim(),
            ),
          ))
              .room;
        }
        if (!emit.isDone) {
          emit(
            state.copyWith(
              room: updatedRoom,
              planSubTab: RoomPlanSubTab.timeline,
              toastMessage: 'Đã chốt lịch cho cả nhóm.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onNotesUpdated(
    RoomNotesUpdated event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _updateRoomPlanUseCase.execute(
          UpdateRoomPlanInput(roomId: state.roomId, notes: event.notes),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã cập nhật lưu ý chung.'));
        }
      },
    );
  }

  Future<void> _onAvailabilitySlotAdded(
    RoomAvailabilitySlotAdded event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _addAvailabilitySlotsUseCase.execute(
          AddAvailabilitySlotsInput(roomId: state.roomId, startsAt: [event.startsAt]),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã thêm khung giờ mới.'));
        }
      },
    );
  }

  Future<void> _onMyAvailabilityToggled(
    RoomMyAvailabilityToggled event,
    Emitter<RoomDetailState> emit,
  ) async {
    final slots = state.room?.availabilitySlots ?? const <AvailabilitySlot>[];
    final nextSelected = slots
        .where((s) => s.id == event.slotId ? !s.availableByMe : s.availableByMe)
        .map((s) => s.id)
        .toList(growable: false);

    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _updateMyAvailabilityUseCase.execute(
          UpdateMyAvailabilityInput(roomId: state.roomId, slotIds: nextSelected),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã lưu lựa chọn giờ rảnh.'));
        }
      },
    );
  }

  Future<void> _onAvailabilityCommentAdded(
    RoomAvailabilityCommentAdded event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _addAvailabilityCommentUseCase.execute(
          AddAvailabilityCommentInput(
            roomId: state.roomId,
            slotId: event.slotId,
            content: event.content,
          ),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã gửi thảo luận ẩn tên.'));
        }
      },
    );
  }

  Future<void> _onAvailabilitySlotSelected(
    RoomAvailabilitySlotSelected event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _selectAvailabilitySlotUseCase.execute(
          SelectAvailabilitySlotInput(roomId: state.roomId, slotId: event.slotId),
        );
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã chốt ngày giờ chính thức.'));
        }
      },
    );
  }

  Future<void> _onAttendanceUpdated(
    RoomAttendanceUpdated event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final roomOut = await _updateAttendanceUseCase.execute(
          UpdateAttendanceInput(roomId: state.roomId, status: event.status),
        );
        final collabOut = await _getRoomCollaborationUseCase.execute(
          GetRoomCollaborationInput(roomId: state.roomId),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              room: roomOut.room,
              collaboration: collabOut.collaboration,
              toastMessage: 'Đã cập nhật trạng thái tham gia.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onRideUpdated(
    RoomRideUpdated event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _updateRideUseCase.execute(
          UpdateRideInput(
            roomId: state.roomId,
            hasVehicle: event.hasVehicle,
            seatsAvailable: event.seatsAvailable,
            pickupArea: event.pickupArea,
            note: event.note,
          ),
        );
        final collabOut = await _getRoomCollaborationUseCase.execute(
          GetRoomCollaborationInput(roomId: state.roomId),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              collaboration: collabOut.collaboration,
              toastMessage: 'Đã lưu thông tin đi lại.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onPreferencesUpdated(
    RoomPreferencesUpdated event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _updatePreferencesUseCase.execute(
          UpdatePreferencesInput(
            roomId: state.roomId,
            preferences: event.preferences,
            budgetMin: event.budgetMin,
            budgetMax: event.budgetMax,
          ),
        );
        final collabOut = await _getRoomCollaborationUseCase.execute(
          GetRoomCollaborationInput(roomId: state.roomId),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              collaboration: collabOut.collaboration,
              toastMessage: 'Đã lưu sở thích và ngân sách.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onCalendarLinkSaved(
    RoomCalendarLinkSaved event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _saveCalendarLinkUseCase.execute(
          SaveCalendarLinkInput(roomId: state.roomId, eventId: event.eventId),
        );
        final linkOut = await _getCalendarLinkUseCase.execute(
          GetCalendarLinkInput(roomId: state.roomId),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              calendarLink: linkOut.calendarLink,
              toastMessage: 'Đã lưu liên kết lịch.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onExpenseSaved(
    RoomExpenseSaved event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        if (event.expenseId != null && event.expenseId!.isNotEmpty) {
          await _updateExpenseUseCase.execute(
            UpdateExpenseInput(
              roomId: state.roomId,
              expenseId: event.expenseId!,
              title: event.title,
              totalAmount: event.totalAmount,
              payers: event.payers,
              shares: event.shares,
              note: event.note,
            ),
          );
        } else {
          await _createExpenseUseCase.execute(
            CreateExpenseInput(
              roomId: state.roomId,
              title: event.title,
              totalAmount: event.totalAmount,
              payers: event.payers,
              shares: event.shares,
              note: event.note,
            ),
          );
        }
        final expensesOut = await _getRoomExpensesUseCase.execute(
          GetRoomExpensesInput(roomId: state.roomId),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              expenses: expensesOut.expenses,
              toastMessage:
                  event.expenseId == null ? 'Đã thêm khoản chi.' : 'Đã cập nhật khoản chi.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onExpenseDeleted(
    RoomExpenseDeleted event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _deleteExpenseUseCase.execute(
          DeleteExpenseInput(roomId: state.roomId, expenseId: event.expenseId),
        );
        final expensesOut = await _getRoomExpensesUseCase.execute(
          GetRoomExpensesInput(roomId: state.roomId),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              expenses: expensesOut.expenses,
              toastMessage: 'Đã xóa khoản chi.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onSettlementCreated(
    RoomSettlementCreated event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _createSettlementUseCase.execute(
          CreateSettlementInput(
            roomId: state.roomId,
            fromMembershipId: event.fromMembershipId,
            toMembershipId: event.toMembershipId,
            amount: event.amount,
          ),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              expenses: out.expenses,
              toastMessage: 'Đã ghi nhận chuyển tiền.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onSettlementStatusUpdated(
    RoomSettlementStatusUpdated event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _updateSettlementStatusUseCase.execute(
          UpdateSettlementStatusInput(
            roomId: state.roomId,
            settlementId: event.settlementId,
            status: event.status,
          ),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              expenses: out.expenses,
              toastMessage: 'Đã cập nhật trạng thái thanh toán.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onAlbumPolicyUpdated(
    RoomAlbumPolicyUpdated event,
    Emitter<RoomDetailState> emit,
  ) async {
    final albumId = state.album?.id;
    if (albumId == null || albumId.isEmpty) {
      return;
    }
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _updateAlbumPolicyUseCase.execute(
          UpdateAlbumPolicyInput(
            albumId: albumId,
            mode: event.mode,
            windowHours: event.windowHours,
          ),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              album: out.album,
              toastMessage: 'Đã lưu thiết lập album.',
            ),
          );
        }
      },
    );
  }

  void _onAlbumFiltersChanged(
    RoomAlbumFiltersChanged event,
    Emitter<RoomDetailState> emit,
  ) {
    emit(
      state.copyWith(
        albumAuthorFilter: event.authorId ?? state.albumAuthorFilter,
        albumMonthFilter: event.month ?? state.albumMonthFilter,
      ),
    );
  }

  Future<void> _onPhotoReactionToggled(
    RoomPhotoReactionToggled event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _togglePhotoReactionUseCase.execute(
          TogglePhotoReactionInput(
            placementId: event.placementId,
            reaction: event.reaction,
            isRemoving: event.isRemoving,
          ),
        );
        await _reloadAlbum(emit);
      },
    );
  }

  Future<void> _onPhotoCommentsRequested(
    RoomPhotoCommentsRequested event,
    Emitter<RoomDetailState> emit,
  ) async {
    final request = ++_photoCommentsRequest;
    emit(state.copyWith(activePhotoPlacementId: event.placementId,
      activePhotoComments: const [], isLoadingPhotoComments: true));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone && request == _photoCommentsRequest && state.activePhotoPlacementId == event.placementId) {
          emit(state.copyWith(isLoadingPhotoComments: false,
            toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      action: () async {
        final out = await _getPlacementCommentsUseCase.execute(
          GetPlacementCommentsInput(placementId: event.placementId),
        );
        if (!emit.isDone && request == _photoCommentsRequest && state.activePhotoPlacementId == event.placementId) {
          emit(state.copyWith(activePhotoComments: out.comments, isLoadingPhotoComments: false));
        }
      },
    );
  }

  Future<void> _onPhotoCommentAdded(
    RoomPhotoCommentAdded event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _addPlacementCommentUseCase.execute(
          AddPlacementCommentInput(
            placementId: event.placementId,
            text: event.text,
            clientMutationId: UuidUtils.v4(),
          ),
        );
        final commentsOut = await _getPlacementCommentsUseCase.execute(
          GetPlacementCommentsInput(placementId: event.placementId),
        );
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(
            state.copyWith(
              activePhotoComments: state.activePhotoPlacementId == event.placementId
                  ? commentsOut.comments : state.activePhotoComments,
              toastMessage: 'Đã gửi bình luận.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onPhotoCommentDeleted(
    RoomPhotoCommentDeleted event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _deletePhotoCommentUseCase.execute(
          DeletePhotoCommentInput(commentId: event.commentId),
        );
        final commentsOut = await _getPlacementCommentsUseCase.execute(
          GetPlacementCommentsInput(placementId: event.placementId),
        );
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(
            state.copyWith(
              activePhotoComments: state.activePhotoPlacementId == event.placementId
                  ? commentsOut.comments : state.activePhotoComments,
              toastMessage: 'Đã xóa bình luận.',
            ),
          );
        }
      },
    );
  }

  Future<void> _onPlacementRemoved(
    RoomPlacementRemoved event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _removePlacementUseCase.execute(
          RemovePlacementInput(placementId: event.placementId, reason: event.reason),
        );
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã gỡ ảnh khỏi album.'));
        }
      },
    );
  }

  Future<void> _onAlbumCommentAdded(
    RoomAlbumCommentAdded event,
    Emitter<RoomDetailState> emit,
  ) async {
    final albumId = state.album?.id;
    if (albumId == null || albumId.isEmpty) {
      return;
    }
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _addAlbumCommentUseCase.execute(
          AddAlbumCommentInput(
            albumId: albumId,
            text: event.text,
            clientMutationId: UuidUtils.v4(),
          ),
        );
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã gửi bình luận album.'));
        }
      },
    );
  }

  Future<void> _onAlbumCommentDeleted(
    RoomAlbumCommentDeleted event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _deleteAlbumCommentUseCase.execute(
          DeleteAlbumCommentInput(commentId: event.commentId),
        );
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã xóa bình luận.'));
        }
      },
    );
  }

  Future<void> _onMomentLibraryRequested(
    RoomMomentLibraryRequested event,
    Emitter<RoomDetailState> emit,
  ) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final out = await _getMyMomentsUseCase.execute(const GetMyMomentsInput());
        if (!emit.isDone) {
          emit(state.copyWith(myMoments: out.moments));
        }
      },
    );
  }

  Future<void> _onMomentAttached(
    RoomMomentAttached event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _addMomentPlacementsUseCase.execute(
          AddMomentPlacementsInput(
            momentId: event.momentId,
            clientMutationId: UuidUtils.v4(),
            roomId: state.roomId,
          ),
        );
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã thêm ảnh vào album kèo.'));
        }
      },
    );
  }

  Future<void> _onRoomClaimed(RoomClaimed event, Emitter<RoomDetailState> emit) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _claimRoomUseCase.execute(ClaimRoomInput(roomId: state.roomId));
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã lưu kèo vào tài khoản của bạn.'));
        }
      },
    );
  }

  Future<void> _onRoomLeft(RoomLeft event, Emitter<RoomDetailState> emit) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _leaveRoomUseCase.execute(LeaveRoomInput(roomId: state.roomId));
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã rời phòng.', shouldPop: true));
        }
      },
    );
  }

  Future<void> _onMemberRemoved(
    RoomMemberRemoved event,
    Emitter<RoomDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        await _removeRoomMemberUseCase.execute(
          RemoveRoomMemberInput(roomId: state.roomId, membershipId: event.membershipId),
        );
        final out = await _getRoomUseCase.execute(GetRoomInput(roomId: state.roomId));
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã mời thành viên ra khỏi phòng.'));
        }
      },
    );
  }

  Future<void> _onRoomEnded(RoomEnded event, Emitter<RoomDetailState> emit) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _endRoomUseCase.execute(EndRoomInput(roomId: state.roomId));
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã kết thúc kèo.'));
        }
      },
    );
  }

  Future<void> _onRoomReopened(RoomReopened event, Emitter<RoomDetailState> emit) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      doOnError: (exception) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: exceptionMessageMapper.map(exception)));
        }
      },
      doOnEventCompleted: () async {
        if (!emit.isDone) {
          emit(state.copyWith(isSubmitting: false));
        }
      },
      action: () async {
        final out = await _reopenRoomUseCase.execute(ReopenRoomInput(roomId: state.roomId));
        await _reloadAlbum(emit);
        if (!emit.isDone) {
          emit(state.copyWith(room: out.room, toastMessage: 'Đã mở lại kèo.'));
        }
      },
    );
  }

  Future<void> _onSseEventReceived(
    RoomSseEventReceived event,
    Emitter<RoomDetailState> emit,
  ) async {
    await event.event.when(
      ready: (_) async {},
      updated: (_) async {
        await _loadAll(state.roomId, emit);
      },
      presence: (data) async {
        if (!emit.isDone) {
          emit(state.copyWith(onlineMembershipIds: data.onlineMembershipIds));
        }
      },
      proposalCreated: (data) async {
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Có đề xuất mới: ${data.title}'));
          await _loadAll(state.roomId, emit);
        }
      },
    );
  }

  void _onFeedbackCleared(
    RoomDetailFeedbackCleared event,
    Emitter<RoomDetailState> emit,
  ) {
    emit(state.copyWith(toastMessage: ''));
  }

  Future<void> _reloadAlbum(Emitter<RoomDetailState> emit) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final album = (await _getRoomAlbumUseCase.execute(
          GetRoomAlbumInput(roomId: state.roomId),
        ))
            .album;
        if (album.id.isEmpty) {
          return;
        }
        final results = await Future.wait([
          _getAlbumPhotosUseCase.execute(GetAlbumPhotosInput(albumId: album.id)),
          _getAlbumCommentsUseCase.execute(GetAlbumCommentsInput(albumId: album.id)),
        ]);
        if (!emit.isDone) {
          emit(
            state.copyWith(
              album: album,
              albumPhotos: (results[0] as GetAlbumPhotosOutput).photos,
              albumComments: (results[1] as GetAlbumCommentsOutput).comments,
            ),
          );
        }
      },
    );
  }
}
