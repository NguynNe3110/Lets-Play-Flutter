// ignore_for_file: missing_run_bloc_catching
import 'dart:async';

import 'package:app/app.dart';
import 'package:app/ui/login/bloc/login.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _Navigator extends Mock implements AppNavigator {}
class _Login extends Mock implements LoginUseCase {}
class _Register extends Mock implements RegisterAccountUseCase {}
class _Google extends Mock implements GoogleLoginUseCase {}

void main() {
  late LoginBloc bloc;
  late _Navigator navigator;
  late _Login login;
  late _Register register;
  late _Google google;

  setUpAll(() {
    registerFallbackValue(const LoginInput(email: '', password: ''));
    registerFallbackValue(const RegisterAccountInput(username: '', email: '', password: '', gender: Gender.other));
    registerFallbackValue(const GoogleLoginInput());
  });
  setUp(() {
    navigator = _Navigator(); login = _Login(); register = _Register(); google = _Google();
    when(() => navigator.replaceAll(any())).thenAnswer((_) async {});
    when(() => navigator.canPopSelfOrChildren).thenReturn(false);
    when(() => login.execute(any())).thenAnswer((_) async => const LoginOutput());
    when(() => register.execute(any())).thenAnswer((_) async => const RegisterAccountOutput());
    when(() => google.execute(any())).thenAnswer((_) async => const GoogleLoginOutput(signedIn: true));
    bloc = LoginBloc(login, register, google)..navigator = navigator;
  });
  tearDown(() async { await bloc.close(); });

  Future<void> fillCredentials({bool registering = false}) async {
    if (registering) {
      bloc.add(const RegistrationModeChanged());
      bloc.add(const DisplayNameTextFieldChanged(displayName: 'Minh'));
    }
    bloc.add(const EmailTextFieldChanged(email: 'user@example.com'));
    bloc.add(const PasswordTextFieldChanged(password: 'password123'));
    await bloc.stream.firstWhere((state) => state.isLoginButtonEnabled);
  }

  test('password is hidden by default and credential logs are redacted', () {
    expect(bloc.state.obscureText, isTrue);
    expect(const PasswordTextFieldChanged(password: 'private-password').toString(), isNot(contains('private-password')));
    expect(const LoginState(password: 'private-password').toString(), isNot(contains('private-password')));
  });

  test('email authentication replaces the stack after success', () async {
    await fillCredentials();
    bloc.add(const LoginButtonPressed());
    await bloc.stream.firstWhere((state) => state.didAuthenticate && !state.showLoginButtonLoading);
    verify(() => login.execute(const LoginInput(email: 'user@example.com', password: 'password123'))).called(1);
    verify(() => navigator.replaceAll([const AppRouteInfo.main()])).called(1);
  });

  test('incorrect credentials stay on the form with an actionable error', () async {
    when(() => login.execute(any())).thenThrow(const RemoteException(kind: RemoteExceptionKind.serverDefined, httpErrorCode: 401));
    await fillCredentials();
    bloc.add(const LoginButtonPressed());
    final failed = await bloc.stream.firstWhere((state) => state.onPageError.isNotEmpty);
    expect(failed.onPageError, contains('Email hoặc mật khẩu chưa đúng'));
    expect(failed.password, 'password123');
    expect(failed.showLoginButtonLoading, isFalse);
    verifyNever(() => navigator.replaceAll(any()));
  });

  test('registration uses the displayed name and never calls legacy login', () async {
    await fillCredentials(registering: true);
    bloc.add(const LoginButtonPressed());
    await bloc.stream.firstWhere((state) => state.didAuthenticate && !state.showLoginButtonLoading);
    verify(() => register.execute(const RegisterAccountInput(username: 'Minh', email: 'user@example.com', password: 'password123', gender: Gender.other))).called(1);
    verifyNever(() => login.execute(any()));
  });

  test('canceling Google returns to the form without an error', () async {
    when(() => google.execute(any())).thenAnswer((_) async => const GoogleLoginOutput(signedIn: false));
    bloc.add(const GoogleLoginButtonPressed());
    final idle = await bloc.stream.firstWhere((state) => !state.showLoginButtonLoading);
    expect(idle.didAuthenticate, isFalse);
    expect(idle.onPageError, isEmpty);
    verifyNever(() => navigator.replaceAll(any()));
  });

  test('email and Google cannot submit concurrently', () async {
    final pending = Completer<LoginOutput>();
    when(() => login.execute(any())).thenAnswer((_) => pending.future);
    await fillCredentials();
    bloc.add(const LoginButtonPressed());
    await bloc.stream.firstWhere((state) => state.showLoginButtonLoading);
    bloc.add(const GoogleLoginButtonPressed());
    bloc.add(const LoginButtonPressed());
    await Future<void>.delayed(Duration.zero);
    verifyNever(() => google.execute(any()));
    pending.complete(const LoginOutput());
    await bloc.stream.firstWhere((state) => state.didAuthenticate && !state.showLoginButtonLoading);
    verify(() => login.execute(any())).called(1);
  });

  test('guest access does not create an account session', () async {
    bloc.add(const ContinueAsGuestPressed());
    await Future<void>.delayed(Duration.zero);
    verify(() => navigator.replaceAll([const AppRouteInfo.main()])).called(1);
    verifyNever(() => login.execute(any()));
    verifyNever(() => google.execute(any()));
  });
}
