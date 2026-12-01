import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../app.dart';
import 'settings_event.dart';
import 'settings_state.dart';

@Injectable()
class SettingsBloc extends BaseBloc<SettingsEvent, SettingsState> {
  SettingsBloc(
    this._getMyAccountUseCase,
    this._getFriendsOverviewUseCase,
    this._respondFriendRequestUseCase,
    this._updateBlockStatusUseCase,
    this._isLoggedInUseCase,
    this._logoutUseCase,
  ) : super(const SettingsState()) {
    on<SettingsInitiated>(_onInitiated, transformer: exhaustMap());
    on<SettingsRefreshed>(_onRefreshed, transformer: exhaustMap());
    on<SettingsFriendRequestResponded>(_onFriendRequestResponded);
    on<SettingsBlockToggled>(_onBlockToggled);
    on<SettingsLogoutRequested>(_onLogoutRequested);
    on<SettingsFeedbackCleared>(_onFeedbackCleared);
  }

  final GetMyAccountUseCase _getMyAccountUseCase;
  final GetFriendsOverviewUseCase _getFriendsOverviewUseCase;
  final RespondFriendRequestUseCase _respondFriendRequestUseCase;
  final UpdateBlockStatusUseCase _updateBlockStatusUseCase;
  final IsLoggedInUseCase _isLoggedInUseCase;
  final LogoutUseCase _logoutUseCase;

  Future<void> _onInitiated(
    SettingsInitiated event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    await _loadAll(emit);
  }

  Future<void> _onRefreshed(
    SettingsRefreshed event,
    Emitter<SettingsState> emit,
  ) async {
    await _loadAll(emit);
  }

  Future<void> _onFriendRequestResponded(
    SettingsFriendRequestResponded event,
    Emitter<SettingsState> emit,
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
        await _loadAll(emit);
        if (!emit.isDone) {
          emit(
            state.copyWith(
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

  Future<void> _onBlockToggled(
    SettingsBlockToggled event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, toastMessage: ''));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        await _updateBlockStatusUseCase.execute(
          UpdateBlockStatusInput(userId: event.userId, block: event.block),
        );
        await _loadAll(emit);
        if (!emit.isDone) {
          emit(
            state.copyWith(
              toastMessage:
                  event.block ? 'Đã chặn người dùng.' : 'Đã bỏ chặn người dùng.',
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

  Future<void> _onLogoutRequested(
    SettingsLogoutRequested event,
    Emitter<SettingsState> emit,
  ) async {
    await runBlocCatching(
      action: () async {
        appBloc.add(const IsLoggedInStatusChanged(isLoggedIn: false));
        await _logoutUseCase.execute(const LogoutInput());
      },
    );
  }

  void _onFeedbackCleared(
    SettingsFeedbackCleared event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(toastMessage: ''));
  }

  Future<void> _loadAll(Emitter<SettingsState> emit) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final isLoggedIn =
            _isLoggedInUseCase.execute(const IsLoggedInInput()).isLoggedIn;
        Account? account;
        var friends = const <Friend>[];
        var incoming = const <FriendRequest>[];
        var outgoing = const <FriendRequest>[];
        var blocked = const <BlockedUser>[];

        try {
          account = (await _getMyAccountUseCase.execute(const GetMyAccountInput()))
              .account;
        } catch (_) {}

        try {
          final overview = await _getFriendsOverviewUseCase.execute(
            const GetFriendsOverviewInput(),
          );
          friends = overview.friends;
          incoming = overview.friendRequests.incoming;
          outgoing = overview.friendRequests.outgoing;
          blocked = overview.blockedUsers;
        } catch (_) {}

        if (!emit.isDone) {
          emit(
            state.copyWith(
              account: account,
              isLoggedIn: isLoggedIn,
              friends: friends,
              incomingRequests: incoming,
              outgoingRequests: outgoing,
              blockedUsers: blocked,
            ),
          );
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
