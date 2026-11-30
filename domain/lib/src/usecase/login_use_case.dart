import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../domain.dart';

part 'login_use_case.freezed.dart';

@Injectable()
class LoginUseCase extends BaseFutureUseCase<LoginInput, LoginOutput> {
  const LoginUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<LoginOutput> buildUseCase(LoginInput input) async {
    if (input.email.trim().length > 254 || !ValidationUtils.isValidEmail(input.email)) {
      throw const ValidationException(ValidationExceptionKind.invalidEmail);
    }

    if (!ValidationUtils.isValidPassword(input.password) || input.password.length > 72) {
      throw const ValidationException(ValidationExceptionKind.invalidPassword);
    }

    await _repository.login(email: input.email.trim(), password: input.password);

    return const LoginOutput();
  }
}

@Freezed(toStringOverride: false)
abstract class LoginInput extends BaseInput with _$LoginInput {
  const LoginInput._();

  @override
  String toString() => 'LoginInput(credentials: [redacted])';

  const factory LoginInput({
    required String email,
    required String password,
  }) = _LoginInput;
}

@freezed
abstract class LoginOutput extends BaseOutput with _$LoginOutput {
  const LoginOutput._();

  const factory LoginOutput() = _LoginOutput;
}
