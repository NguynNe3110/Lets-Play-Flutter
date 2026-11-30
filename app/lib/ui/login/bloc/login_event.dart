import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_event.dart';

part 'login_event.freezed.dart';

abstract class LoginEvent extends BaseBlocEvent {
  const LoginEvent();
}

@Freezed(toStringOverride: false)
abstract class EmailTextFieldChanged extends LoginEvent with _$EmailTextFieldChanged {
  const EmailTextFieldChanged._();
  const factory EmailTextFieldChanged({required String email}) = _EmailTextFieldChanged;
  @override
  String toString() => 'EmailTextFieldChanged([redacted])';
}

@Freezed(toStringOverride: false)
abstract class PasswordTextFieldChanged extends LoginEvent with _$PasswordTextFieldChanged {
  const PasswordTextFieldChanged._();
  const factory PasswordTextFieldChanged({required String password}) = _PasswordTextFieldChanged;
  @override
  String toString() => 'PasswordTextFieldChanged([redacted])';
}

@Freezed(toStringOverride: false)
abstract class DisplayNameTextFieldChanged extends LoginEvent with _$DisplayNameTextFieldChanged {
  const DisplayNameTextFieldChanged._();
  const factory DisplayNameTextFieldChanged({required String displayName}) = _DisplayNameTextFieldChanged;
  @override
  String toString() => 'DisplayNameTextFieldChanged([redacted])';
}

@freezed
abstract class EyeIconPressed extends LoginEvent with _$EyeIconPressed {
  const EyeIconPressed._();
  const factory EyeIconPressed() = _EyeIconPressed;
}

@freezed
abstract class LoginButtonPressed extends LoginEvent with _$LoginButtonPressed {
  const LoginButtonPressed._();
  const factory LoginButtonPressed() = _LoginButtonPressed;
}

@freezed
abstract class GoogleLoginButtonPressed extends LoginEvent with _$GoogleLoginButtonPressed {
  const GoogleLoginButtonPressed._();
  const factory GoogleLoginButtonPressed() = _GoogleLoginButtonPressed;
}

@freezed
abstract class RegistrationModeChanged extends LoginEvent with _$RegistrationModeChanged {
  const RegistrationModeChanged._();
  const factory RegistrationModeChanged() = _RegistrationModeChanged;
}

@freezed
abstract class ContinueAsGuestPressed extends LoginEvent with _$ContinueAsGuestPressed {
  const ContinueAsGuestPressed._();
  const factory ContinueAsGuestPressed() = _ContinueAsGuestPressed;
}
