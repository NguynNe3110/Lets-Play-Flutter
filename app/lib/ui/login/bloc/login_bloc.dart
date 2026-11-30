import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../app.dart';
import 'login.dart';

@Injectable()
class LoginBloc extends BaseBloc<LoginEvent, LoginState> {
  LoginBloc(this._loginUseCase, this._registerUseCase, this._googleLoginUseCase)
      : super(const LoginState()) {
    on<EmailTextFieldChanged>((event, emit) => emit(state.copyWith(
      email: event.email,
      isLoginButtonEnabled: _enabled(email: event.email),
      onPageError: '',
    )));
    on<PasswordTextFieldChanged>((event, emit) => emit(state.copyWith(
      password: event.password,
      isLoginButtonEnabled: _enabled(password: event.password),
      onPageError: '',
    )));
    on<DisplayNameTextFieldChanged>((event, emit) => emit(state.copyWith(
      displayName: event.displayName,
      isLoginButtonEnabled: _enabled(displayName: event.displayName),
      onPageError: '',
    )));
    on<EyeIconPressed>((event, emit) => emit(state.copyWith(obscureText: !state.obscureText)));
    on<RegistrationModeChanged>((event, emit) {
      if (state.showLoginButtonLoading) return;
      final registering = !state.isRegistering;
      emit(state.copyWith(
        isRegistering: registering,
        isLoginButtonEnabled: _enabled(registering: registering),
        onPageError: '',
      ));
    });
    on<LoginButtonPressed>(_onLoginButtonPressed);
    on<GoogleLoginButtonPressed>(_onGoogleLoginButtonPressed);
    on<ContinueAsGuestPressed>(_onContinueAsGuestPressed);
  }

  final LoginUseCase _loginUseCase;
  final RegisterAccountUseCase _registerUseCase;
  final GoogleLoginUseCase _googleLoginUseCase;

  bool _enabled({String? email, String? password, String? displayName, bool? registering}) =>
      (email ?? state.email).trim().isNotEmpty &&
      (password ?? state.password).isNotEmpty &&
      (!(registering ?? state.isRegistering) || (displayName ?? state.displayName).trim().isNotEmpty);

  Future<void> _onLoginButtonPressed(LoginButtonPressed event, Emitter<LoginState> emit) {
    if (!state.isLoginButtonEnabled) return Future.value();
    final snapshot = state;
    return _authenticate(emit, () async {
      if (snapshot.isRegistering) {
        await _registerUseCase.execute(RegisterAccountInput(
          username: snapshot.displayName,
          email: snapshot.email,
          password: snapshot.password,
          gender: Gender.other,
        ));
      } else {
        await _loginUseCase.execute(LoginInput(email: snapshot.email, password: snapshot.password));
      }
      return true;
    });
  }

  Future<void> _onGoogleLoginButtonPressed(GoogleLoginButtonPressed event, Emitter<LoginState> emit) =>
      _authenticate(emit, () async {
        final output = await _googleLoginUseCase.execute(const GoogleLoginInput());
        return output.signedIn;
      }, google: true);

  Future<void> _authenticate(
    Emitter<LoginState> emit,
    Future<bool> Function() operation, {
    bool google = false,
  }) async {
    if (state.showLoginButtonLoading) return;
    emit(state.copyWith(
      showLoginButtonLoading: true,
      isGoogleSigningIn: google,
      onPageError: '',
    ));
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      forceHandleError: (_) => false,
      action: () async {
        if (await operation()) {
          if (!emit.isDone) emit(state.copyWith(didAuthenticate: true));
          await navigator.replaceAll([const AppRouteInfo.main()]);
        }
      },
      doOnError: (error) async {
        if (!emit.isDone) emit(state.copyWith(onPageError: _errorMessage(error)));
      },
      doOnSuccessOrError: () async {
        if (!emit.isDone) {
          emit(state.copyWith(showLoginButtonLoading: false, isGoogleSigningIn: false));
        }
      },
    );
  }

  Future<void> _onContinueAsGuestPressed(ContinueAsGuestPressed event, Emitter<LoginState> emit) =>
      runBlocCatching(
        handleLoading: false,
        action: () async {
          if (state.showLoginButtonLoading) return;
          if (navigator.canPopSelfOrChildren) {
            await navigator.pop();
          } else {
            await navigator.replaceAll([const AppRouteInfo.main()]);
          }
        },
      );

  String _errorMessage(AppException error) {
    if (error is ValidationException) {
      return switch (error.kind) {
        ValidationExceptionKind.invalidEmail || ValidationExceptionKind.emptyEmail =>
          'Bạn kiểm tra lại địa chỉ email nhé.',
        ValidationExceptionKind.invalidUserName => 'Tên hiển thị cần từ 1 đến 60 ký tự.',
        ValidationExceptionKind.invalidPassword => state.isRegistering
            ? 'Mật khẩu cần từ 8 đến 72 ký tự.'
            : 'Bạn kiểm tra lại mật khẩu nhé.',
        _ => 'Thông tin chưa hợp lệ. Bạn kiểm tra lại nhé.',
      };
    }
    if (error is RemoteException) {
      if (error.httpErrorCode == 401) return 'Email hoặc mật khẩu chưa đúng. Bạn thử lại nhé.';
      if (error.httpErrorCode == 409) return 'Email này đã được đăng ký. Hãy chuyển sang đăng nhập.';
      if (error.kind == RemoteExceptionKind.network ||
          error.kind == RemoteExceptionKind.noInternet || error.kind == RemoteExceptionKind.timeout) {
        return 'Chưa thể kết nối. Kiểm tra mạng rồi thử lại nhé.';
      }
      if (error.generalServerMessage?.startsWith('Đăng nhập Google') == true ||
          error.generalServerMessage?.startsWith('Chưa thể đăng nhập Google') == true ||
          error.generalServerMessage?.startsWith('Thiết bị này') == true) {
        return error.generalServerMessage!;
      }
    }
    return 'Chưa thể đăng nhập lúc này. Bạn thử lại sau nhé.';
  }
}
