import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../app.dart';
import 'main.dart';

@Injectable()
class MainBloc extends BaseBloc<MainEvent, MainState> {
  MainBloc(this._getUnreadSummaryUseCase) : super(const MainState()) {
    on<MainPageInitiated>(
      _onMainPageInitiated,
      transformer: log(),
    );
    on<MainUnreadRefreshRequested>(
      _onMainUnreadRefreshRequested,
      transformer: throttleTime(),
    );
    on<MainBottomNavVisibilityChanged>(
      _onMainBottomNavVisibilityChanged,
      transformer: distinct(),
    );
  }

  final GetUnreadSummaryUseCase _getUnreadSummaryUseCase;

  FutureOr<void> _onMainPageInitiated(
    MainPageInitiated event,
    Emitter<MainState> emit,
  ) async {
    await _refreshUnreadSummary(emit);
  }

  FutureOr<void> _onMainUnreadRefreshRequested(
    MainUnreadRefreshRequested event,
    Emitter<MainState> emit,
  ) async {
    await _refreshUnreadSummary(emit);
  }

  void _onMainBottomNavVisibilityChanged(
    MainBottomNavVisibilityChanged event,
    Emitter<MainState> emit,
  ) {
    if (state.isBottomNavVisible == event.isVisible) {
      return;
    }
    emit(state.copyWith(isBottomNavVisible: event.isVisible));
  }

  Future<void> _refreshUnreadSummary(Emitter<MainState> emit) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final output = await _getUnreadSummaryUseCase.execute(
          const GetUnreadSummaryInput(),
        );
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            unreadMessagesCount: output.summary.conversationUnreadTotal,
          ),
        );
      },
    );
  }
}
