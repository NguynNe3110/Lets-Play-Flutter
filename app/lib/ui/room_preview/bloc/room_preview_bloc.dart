

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../base/bloc/base_bloc.dart';
import 'room_preview_event.dart';
import 'room_preview_state.dart';

@Injectable()
class RoomPreviewBloc extends BaseBloc<RoomPreviewEvent, RoomPreviewState> {

  RoomPreviewBloc(
    this._previewRoomUseCase,
  ) : super(const RoomPreviewState()) {
    on<RoomInviteCodeChanged>(_onRoomInviteCodeChanged);

    on<RoomPreviewButtonPressed>(
      _onRoomPreviewButtonPressed,
      transformer: exhaustMap(),
    );
  }
  final PreviewRoomUseCase _previewRoomUseCase;

  void _onRoomInviteCodeChanged(
    RoomInviteCodeChanged event,
      Emitter<RoomPreviewState> emit,
  ) {
    if(state.isSubmitting || state.inviteCode == event.inviteCode){
      return;
    }

    emit(
      state.copyWith(
        inviteCode: event.inviteCode,
        roomPreview: RoomPreviewState.defaultRoomPreview,
        onPageError: RoomPreviewState.defaultOnPageError,
      )
    );;
  }

  Future<void> _onRoomPreviewButtonPressed(
      RoomPreviewButtonPressed event,
      Emitter<RoomPreviewState> emit,
  ) async {
    if(state.isSubmitting) {
      return;
    }

    final inviteCode = state.inviteCode.trim();

    if(inviteCode.isEmpty) {
      emit(
        state.copyWith(
          roomPreview: RoomPreviewState.defaultRoomPreview,
          onPageError: 'Bạn hãy nhập mã mời của phòng',
        )
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        roomPreview: RoomPreviewState.defaultRoomPreview,
        onPageError: RoomPreviewState.defaultOnPageError,
      )
    );

    await runBlocCatching(
      handleLoading: false,
        handleError: false,
        handleRetry: false,
        action: () async {

        final output = await _previewRoomUseCase.execute(
          PreviewRoomInput(inviteCode: inviteCode)
        );

        if(emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            roomPreview: output.roomPreview,
          )
        );

      },
      doOnError: (exception) async {
          if(emit.isDone) {
            return;
          }

          emit(
            state.copyWith(
              onPageError: exceptionMessageMapper.map(exception),
            )
          );
      },
      doOnEventCompleted: () async {
        if(emit.isDone) return;

        emit(
          state.copyWith(
            isSubmitting: RoomPreviewState.defaultIsSubmitting
          )
        );
      }
    );
  }
}