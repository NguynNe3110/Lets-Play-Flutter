import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../base/bloc/base_bloc.dart';
import 'room_preview_event.dart';
import 'room_preview_state.dart';

@Injectable()
class RoomPreviewBloc extends BaseBloc<RoomPreviewEvent, RoomPreviewState> {
  RoomPreviewBloc(
    this._previewRoomUseCase,
    this._joinRoomUseCase,
    this._getMyAccountUseCase,
  ) : super(const RoomPreviewState()) {
    on<RoomPreviewInitiated>(_onRoomPreviewInitiated);
    on<RoomInviteCodeChanged>(_onRoomInviteCodeChanged);
    on<RoomJoinDisplayNameChanged>(_onRoomJoinDisplayNameChanged);
    on<RoomPreviewButtonPressed>(
      _onRoomPreviewButtonPressed,
      transformer: exhaustMap(),
    );
    on<RoomJoinButtonPressed>(
      _onRoomJoinButtonPressed,
      transformer: exhaustMap(),
    );
  }

  final PreviewRoomUseCase _previewRoomUseCase;
  final JoinRoomUseCase _joinRoomUseCase;
  final GetMyAccountUseCase _getMyAccountUseCase;

  Future<void> _onRoomPreviewInitiated(
    RoomPreviewInitiated event,
    Emitter<RoomPreviewState> emit,
  ) async {
    final initialCode = event.initialInviteCode?.trim() ?? '';
    if (initialCode.isNotEmpty) {
      emit(state.copyWith(inviteCode: initialCode));
    }

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final accountOut = await _getMyAccountUseCase.execute(const GetMyAccountInput());
        final name = accountOut.account?.displayName.trim() ?? '';
        if (!emit.isDone && name.isNotEmpty) {
          emit(state.copyWith(displayName: name));
        }
      },
    );
  }

  void _onRoomInviteCodeChanged(
    RoomInviteCodeChanged event,
    Emitter<RoomPreviewState> emit,
  ) {
    if (state.isSubmitting || state.isJoining || state.inviteCode == event.inviteCode) {
      return;
    }

    emit(
      state.copyWith(
        inviteCode: event.inviteCode,
        roomPreview: RoomPreviewState.defaultRoomPreview,
        onPageError: RoomPreviewState.defaultOnPageError,
      ),
    );
  }

  void _onRoomJoinDisplayNameChanged(
    RoomJoinDisplayNameChanged event,
    Emitter<RoomPreviewState> emit,
  ) {
    if (state.isJoining) {
      return;
    }
    emit(
      state.copyWith(
        displayName: event.displayName,
        onPageError: RoomPreviewState.defaultOnPageError,
      ),
    );
  }

  Future<void> _onRoomPreviewButtonPressed(
    RoomPreviewButtonPressed event,
    Emitter<RoomPreviewState> emit,
  ) async {
    if (state.isSubmitting) {
      return;
    }

    final inviteCode = state.inviteCode.trim();
    if (inviteCode.isEmpty) {
      emit(
        state.copyWith(
          roomPreview: RoomPreviewState.defaultRoomPreview,
          onPageError: 'Bạn hãy nhập mã mời của phòng',
        ),
      );

      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        roomPreview: RoomPreviewState.defaultRoomPreview,
        onPageError: RoomPreviewState.defaultOnPageError,
      ),
    );

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final output = await _previewRoomUseCase.execute(
          PreviewRoomInput(inviteCode: inviteCode),
        );

        if (emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            roomPreview: output.roomPreview,
          ),
        );
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            onPageError: exceptionMessageMapper.map(exception),
          ),
        );
      },
      doOnEventCompleted: () async {
        if (emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            isSubmitting: RoomPreviewState.defaultIsSubmitting,
          ),
        );
      },
    );
  }

  Future<void> _onRoomJoinButtonPressed(
    RoomJoinButtonPressed event,
    Emitter<RoomPreviewState> emit,
  ) async {
    if (state.isJoining || state.roomPreview == null) {
      return;
    }

    final inviteCode = state.inviteCode.trim();
    final displayName = state.displayName.trim();
    if (inviteCode.isEmpty || displayName.isEmpty) {
      emit(
        state.copyWith(
          onPageError: 'Vui lòng nhập mã mời và tên hiển thị của bạn.',
        ),
      );

      return;
    }

    emit(
      state.copyWith(
        isJoining: true,
        onPageError: RoomPreviewState.defaultOnPageError,
      ),
    );

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final output = await _joinRoomUseCase.execute(
          JoinRoomInput(
            guestId: UuidUtils.v4(),
            displayName: displayName,
            inviteCode: inviteCode,
          ),
        );

        if (emit.isDone) {
          return;
        }

        await navigator.replace(
          AppRouteInfo.roomDetail(roomId: output.room.id),
        );
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            onPageError: exceptionMessageMapper.map(exception),
          ),
        );
      },
      doOnEventCompleted: () async {
        if (emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            isJoining: RoomPreviewState.defaultIsJoining,
          ),
        );
      },
    );
  }
}
