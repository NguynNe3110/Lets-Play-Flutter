import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'settings_state.freezed.dart';

@freezed
abstract class SettingsState extends BaseBlocState with _$SettingsState {
  const SettingsState._();

  const factory SettingsState({
    Account? account,
    @Default(false) bool isLoggedIn,
    @Default(<Friend>[]) List<Friend> friends,
    @Default(<FriendRequest>[]) List<FriendRequest> incomingRequests,
    @Default(<FriendRequest>[]) List<FriendRequest> outgoingRequests,
    @Default(<BlockedUser>[]) List<BlockedUser> blockedUsers,
    @Default(true) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default('') String toastMessage,
  }) = _SettingsState;
}
