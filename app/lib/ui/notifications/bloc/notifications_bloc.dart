import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../base/bloc/base_bloc.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

@Injectable()
class NotificationsBloc extends BaseBloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(
    this._getAggregatedNotificationsUseCase,
    this._markRoomNotificationsReadUseCase,
    this._getFriendsOverviewUseCase,
    this._respondFriendRequestUseCase,
  ) : super(const NotificationsState()) {
    on<NotificationsInitiated>(_onInitiated, transformer: exhaustMap());
    on<NotificationsRefreshed>(_onRefreshed, transformer: exhaustMap());
    on<NotificationsFilterChanged>(_onFilterChanged);
    on<NotificationsAllMarkedRead>(_onAllMarkedRead);
    on<NotificationRoomMarkedRead>(_onRoomMarkedRead);
    on<NotificationFriendRequestResponded>(_onFriendRequestResponded);
    on<NotificationsFeedbackCleared>(_onFeedbackCleared);
  }

  final GetAggregatedNotificationsUseCase _getAggregatedNotificationsUseCase;
  final MarkRoomNotificationsReadUseCase _markRoomNotificationsReadUseCase;
  final GetFriendsOverviewUseCase _getFriendsOverviewUseCase;
  final RespondFriendRequestUseCase _respondFriendRequestUseCase;

  Future<void> _onInitiated(
    NotificationsInitiated event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    await _loadAll(emit);
  }

  Future<void> _onRefreshed(
    NotificationsRefreshed event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(errorMessage: ''));
    await _loadAll(emit);
  }

  void _onFilterChanged(
    NotificationsFilterChanged event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }

  Future<void> _onAllMarkedRead(
    NotificationsAllMarkedRead event,
    Emitter<NotificationsState> emit,
  ) async {
    final unreadRoomIds = state.notifications
        .where((n) => !n.read && n.roomId.isNotEmpty)
        .map((n) => n.roomId)
        .toSet();
    if (unreadRoomIds.isEmpty) {
      return;
    }

    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await Future.wait(
          unreadRoomIds.map(
            (roomId) => _markRoomNotificationsReadUseCase.execute(
              MarkRoomNotificationsReadInput(roomId: roomId),
            ),
          ),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              notifications: state.notifications
                  .map((n) => n.copyWith(read: true))
                  .toList(growable: false),
              toastMessage: 'Đã đánh dấu tất cả thông báo là đã đọc.',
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

  Future<void> _onRoomMarkedRead(
    NotificationRoomMarkedRead event,
    Emitter<NotificationsState> emit,
  ) async {
    if (event.roomId.isEmpty) {
      return;
    }
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await _markRoomNotificationsReadUseCase.execute(
          MarkRoomNotificationsReadInput(roomId: event.roomId),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              notifications: state.notifications
                  .map((n) => n.roomId == event.roomId ? n.copyWith(read: true) : n)
                  .toList(growable: false),
            ),
          );
        }
      },
    );
  }

  Future<void> _onFriendRequestResponded(
    NotificationFriendRequestResponded event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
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
        if (!emit.isDone) {
          emit(
            state.copyWith(
              incomingRequests: state.incomingRequests
                  .where((r) => r.id != event.requestId)
                  .toList(growable: false),
              toastMessage: event.accept
                  ? 'Đã chấp nhận lời mời kết bạn.'
                  : 'Đã từ chối lời mời kết bạn.',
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

  void _onFeedbackCleared(
    NotificationsFeedbackCleared event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(toastMessage: ''));
  }

  Future<void> _loadAll(Emitter<NotificationsState> emit) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final notifOut = await _getAggregatedNotificationsUseCase.execute(
          const GetAggregatedNotificationsInput(),
        );
        var incoming = const <FriendRequest>[];
        try {
          final friendsOut = await _getFriendsOverviewUseCase.execute(
            const GetFriendsOverviewInput(),
          );
          incoming = friendsOut.friendRequests.incoming;
        } catch (_) {
          // Friends endpoint may fail when unauthenticated.
        }

        if (!emit.isDone) {
          emit(
            state.copyWith(
              notifications: notifOut.notifications,
              incomingRequests: incoming,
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
