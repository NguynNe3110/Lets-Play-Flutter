import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../base/bloc/base_bloc.dart';
import 'rooms_event.dart';
import 'rooms_state.dart';

@Injectable()
class RoomsBloc extends BaseBloc<RoomsEvent, RoomsState> {
  RoomsBloc(
    this._getAccountRoomsUseCase,
    this._getMyRoomsUseCase,
    this._createRoomUseCase,
    this._getMyAccountUseCase,
  ) : super(const RoomsState()) {
    on<RoomsPageInitiated>(
      _onRoomsPageInitiated,
      transformer: exhaustMap(),
    );
    on<RoomsRefreshed>(
      _onRoomsRefreshed,
      transformer: exhaustMap(),
    );
    on<RoomsFilterChanged>(_onRoomsFilterChanged);
    on<RoomsCreateSubmitted>(
      _onRoomsCreateSubmitted,
      transformer: exhaustMap(),
    );
    on<RoomsNavigationHandled>(_onRoomsNavigationHandled);
  }

  final GetAccountRoomsUseCase _getAccountRoomsUseCase;
  final GetMyRoomsUseCase _getMyRoomsUseCase;
  final CreateRoomUseCase _createRoomUseCase;
  final GetMyAccountUseCase _getMyAccountUseCase;

  Future<void> _onRoomsPageInitiated(
    RoomsPageInitiated event,
    Emitter<RoomsState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: '',
      ),
    );
    await _loadAllRooms(emit);
  }

  Future<void> _onRoomsRefreshed(
    RoomsRefreshed event,
    Emitter<RoomsState> emit,
  ) async {
    emit(state.copyWith(errorMessage: ''));
    await _loadAllRooms(emit);
  }

  void _onRoomsFilterChanged(
    RoomsFilterChanged event,
    Emitter<RoomsState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onRoomsNavigationHandled(
    RoomsNavigationHandled event,
    Emitter<RoomsState> emit,
  ) {
    emit(state.copyWith(createdRoomId: null));
  }

  Future<void> _onRoomsCreateSubmitted(
    RoomsCreateSubmitted event,
    Emitter<RoomsState> emit,
  ) async {
    final roomName = event.roomName.trim();
    final displayName = event.displayName.trim();
    if (roomName.isEmpty || displayName.isEmpty) {
      emit(
        state.copyWith(
          createErrorMessage: 'Vui lòng nhập tên kèo và tên hiển thị của bạn.',
        ),
      );

      return;
    }

    emit(
      state.copyWith(
        isCreating: true,
        createErrorMessage: '',
      ),
    );

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final output = await _createRoomUseCase.execute(
          CreateRoomInput(
            requestId: UuidUtils.v4(),
            guestId: UuidUtils.v4(),
            displayName: displayName,
            roomName: roomName,
            eventDate: event.eventDate,
            eventTime: event.eventTime,
            region: event.region?.trim().isEmpty ?? true ? null : event.region?.trim(),
          ),
        );

        if (emit.isDone) {
          return;
        }

        final createdAccountRoom = AccountRoom(
          id: output.room.id,
          name: output.room.name,
          inviteCode: output.room.inviteCode,
          phase: output.room.phase,
          status: output.room.status,
          eventDate: output.room.eventDate,
          eventTime: output.room.eventTime,
          region: output.room.region,
          createdAt: output.room.createdAt,
          revision: output.room.revision,
          memberCount: output.room.memberCount,
          role: output.room.member?.role ?? RoomRole.host,
        );

        final updated = [
          createdAccountRoom,
          ...state.rooms.where((r) => r.id != createdAccountRoom.id),
        ];

        emit(
          state.copyWith(
            rooms: updated,
            defaultDisplayName: displayName,
            createdRoomId: output.room.id,
          ),
        );
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            createErrorMessage: exceptionMessageMapper.map(exception),
          ),
        );
      },
      doOnEventCompleted: () async {
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(isCreating: false));
      },
    );
  }

  Future<void> _loadAllRooms(Emitter<RoomsState> emit) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        var accountRooms = <AccountRoom>[];
        var myRooms = <MyRoom>[];
        String? accountError;
        var resolvedDisplayName = state.defaultDisplayName;

        try {
          final accountOutput = await _getMyAccountUseCase.execute(const GetMyAccountInput());
          if (accountOutput.account != null && accountOutput.account!.displayName.isNotEmpty) {
            resolvedDisplayName = accountOutput.account!.displayName;
          }
        } catch (_) {
          // Optional for guest mode.
        }

        try {
          final accountRoomsOut = await _getAccountRoomsUseCase.execute(
            const GetAccountRoomsInput(),
          );
          accountRooms = accountRoomsOut.rooms;
        } catch (e) {
          accountError = e is AppException ? exceptionMessageMapper.map(e) : e.toString();
        }

        try {
          final myRoomsOut = await _getMyRoomsUseCase.execute(const GetMyRoomsInput());
          myRooms = myRoomsOut.rooms;
        } catch (_) {
          // Ignore if no guest/account tokens yet.
        }

        final byId = <String, AccountRoom>{
          for (final room in accountRooms) room.id: room,
        };
        for (final myRoom in myRooms) {
          byId.putIfAbsent(
            myRoom.roomId,
            () => AccountRoom(
              id: myRoom.roomId,
              name: myRoom.name,
              inviteCode: myRoom.inviteCode,
              phase: myRoom.phase,
              status: RoomStatus.open,
              revision: myRoom.revision,
              memberCount: myRoom.memberCount,
              role: myRoom.viewerRole,
            ),
          );
        }

        if (emit.isDone) {
          return;
        }

        final merged = byId.values.toList(growable: false);
        emit(
          state.copyWith(
            rooms: merged,
            defaultDisplayName: resolvedDisplayName,
            errorMessage: merged.isEmpty && accountError != null && myRooms.isEmpty
                ? ''
                : '',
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
}
