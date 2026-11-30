import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../base/bloc/base_bloc.dart';
import 'timeline_event.dart';
import 'timeline_state.dart';

@Injectable()
class TimelineBloc extends BaseBloc<TimelineEvent, TimelineState> {
  TimelineBloc(
    this._getMyMomentsUseCase,
    this._addMomentPlacementsUseCase,
    this._removePlacementUseCase,
    this._deleteMomentUseCase,
    this._getAccountRoomsUseCase,
    this._getMyRoomsUseCase,
  ) : super(const TimelineState()) {
    on<TimelineInitiated>(_onInitiated, transformer: exhaustMap());
    on<TimelineRefreshed>(_onRefreshed, transformer: exhaustMap());
    on<TimelineLayoutToggled>(_onLayoutToggled);
    on<TimelineMonthFilterChanged>(_onMonthFilterChanged);
    on<TimelinePlacementRemoved>(_onPlacementRemoved);
    on<TimelineMomentAttachedToRoom>(_onMomentAttachedToRoom);
    on<TimelineMomentDeleted>(_onMomentDeleted);
    on<TimelineFeedbackCleared>(_onFeedbackCleared);
  }

  final GetMyMomentsUseCase _getMyMomentsUseCase;
  final AddMomentPlacementsUseCase _addMomentPlacementsUseCase;
  final RemovePlacementUseCase _removePlacementUseCase;
  final DeleteMomentUseCase _deleteMomentUseCase;
  final GetAccountRoomsUseCase _getAccountRoomsUseCase;
  final GetMyRoomsUseCase _getMyRoomsUseCase;

  Future<void> _onInitiated(
    TimelineInitiated event,
    Emitter<TimelineState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    await _loadData(emit);
  }

  Future<void> _onRefreshed(
    TimelineRefreshed event,
    Emitter<TimelineState> emit,
  ) async {
    emit(state.copyWith(errorMessage: ''));
    await _loadData(emit);
  }

  void _onLayoutToggled(
    TimelineLayoutToggled event,
    Emitter<TimelineState> emit,
  ) {
    emit(state.copyWith(isGridView: !state.isGridView));
  }

  void _onMonthFilterChanged(
    TimelineMonthFilterChanged event,
    Emitter<TimelineState> emit,
  ) {
    emit(state.copyWith(selectedMonthKey: event.monthKey));
  }

  Future<void> _onPlacementRemoved(
    TimelinePlacementRemoved event,
    Emitter<TimelineState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await _removePlacementUseCase.execute(
          RemovePlacementInput(placementId: event.placementId),
        );
        await _loadData(emit);
        if (!emit.isDone) {
          emit(
            state.copyWith(
              toastMessage: 'Đã gỡ nơi đăng. Ảnh gốc vẫn được giữ trong thư viện.',
            ),
          );
        }
      },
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
    );
  }

  Future<void> _onMomentAttachedToRoom(
    TimelineMomentAttachedToRoom event,
    Emitter<TimelineState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await _addMomentPlacementsUseCase.execute(
          AddMomentPlacementsInput(
            momentId: event.momentId,
            clientMutationId: UuidUtils.v4(),
            roomId: event.roomId,
          ),
        );
        await _loadData(emit);
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã chia sẻ thêm vào album kèo.'));
        }
      },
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
    );
  }

  Future<void> _onMomentDeleted(
    TimelineMomentDeleted event,
    Emitter<TimelineState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await _deleteMomentUseCase.execute(DeleteMomentInput(momentId: event.momentId));
        await _loadData(emit);
        if (!emit.isDone) {
          emit(state.copyWith(toastMessage: 'Đã xóa ảnh ở mọi nơi.'));
        }
      },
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
    );
  }

  void _onFeedbackCleared(
    TimelineFeedbackCleared event,
    Emitter<TimelineState> emit,
  ) {
    emit(state.copyWith(toastMessage: ''));
  }

  Future<void> _loadData(Emitter<TimelineState> emit) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        var moments = <Moment>[];
        try {
          moments = (await _getMyMomentsUseCase.execute(const GetMyMomentsInput())).moments;
        } catch (e) {
          // If unauthenticated (401), show empty state cleanly without blocking calendar.
          if (e is RemoteException && e.httpErrorCode == 401) {
            moments = const [];
          } else {
            rethrow;
          }
        }

        final roomsById = <String, AccountRoom>{};
        try {
          final accountRooms = (await _getAccountRoomsUseCase.execute(
            const GetAccountRoomsInput(),
          ))
              .rooms;
          for (final r in accountRooms) {
            roomsById[r.id] = r;
          }
        } catch (_) {}
        try {
          final myRooms = (await _getMyRoomsUseCase.execute(const GetMyRoomsInput())).rooms;
          for (final r in myRooms) {
            roomsById.putIfAbsent(
              r.roomId,
              () => AccountRoom(
                id: r.roomId,
                name: r.name,
                inviteCode: r.inviteCode,
                phase: r.phase,
                status: RoomStatus.open,
                memberCount: r.memberCount,
                role: r.viewerRole,
              ),
            );
          }
        } catch (_) {}

        final sorted = [...moments]
          ..sort((a, b) {
            final aTime = a.publishedAt;
            final bTime = b.publishedAt;
            if (aTime == null && bTime == null) {
              return 0;
            }
            if (aTime == null) {
              return 1;
            }
            if (bTime == null) {
              return -1;
            }

            return bTime.compareTo(aTime);
          });

        if (!emit.isDone) {
          emit(
            state.copyWith(
              moments: sorted,
              availableRooms: roomsById.values.toList(growable: false),
            ),
          );
        }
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
}
