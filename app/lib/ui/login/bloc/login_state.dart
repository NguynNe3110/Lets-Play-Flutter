import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_state.dart';

part 'login_state.freezed.dart';

@Freezed(toStringOverride: false)
abstract class LoginState extends BaseBlocState with _$LoginState {
  const LoginState._();

  const factory LoginState({
    @Default('') String email,
    @Default('') String password,
    @Default('') String displayName,
    @Default(false) bool isRegistering,
    @Default(false) bool isLoginButtonEnabled,
    @Default(true) bool obscureText,
    @Default('') String onPageError,
    @Default(false) bool showLoginButtonLoading,
    @Default(false) bool isGoogleSigningIn,
    @Default(false) bool didAuthenticate,
  }) = _LoginState;

  @override
  String toString() => 'LoginState(credentials: [redacted], busy: $showLoginButtonLoading)';
}
