import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:shared/shared.dart';

import '../../domain.dart';

part 'register_account_use_case.freezed.dart';

@Injectable()
class RegisterAccountUseCase
    extends BaseFutureUseCase<RegisterAccountInput, RegisterAccountOutput> {
  const RegisterAccountUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<RegisterAccountOutput> buildUseCase(RegisterAccountInput input) async {
    if (!ValidationUtils.isValidEmail(input.email) || input.email.trim().length > 254) {
      throw const ValidationException(ValidationExceptionKind.invalidEmail);
    }
    if (input.password.length < 8 || input.password.length > 72) {
      throw const ValidationException(ValidationExceptionKind.invalidPassword);
    }
    if (input.username.trim().isEmpty || input.username.trim().length > 60) {
      throw const ValidationException(ValidationExceptionKind.invalidUserName);
    }
    await _repository.register(
      email: input.email.trim(),
      username: input.username.trim(),
      password: input.password,
      gender: input.gender,
    );

    return const RegisterAccountOutput();
  }
}

@Freezed(toStringOverride: false)
abstract class RegisterAccountInput extends BaseInput with _$RegisterAccountInput {
  const RegisterAccountInput._();

  @override
  String toString() => 'RegisterAccountInput(credentials: [redacted])';

  const factory RegisterAccountInput({
    required String username,
    required String email,
    required String password,
    required Gender gender,
  }) = _RegisterAccountInput;
}

@freezed
abstract class RegisterAccountOutput extends BaseOutput with _$RegisterAccountOutput {
  const RegisterAccountOutput._();

  const factory RegisterAccountOutput() = _RegisterAccountOutput;
}
