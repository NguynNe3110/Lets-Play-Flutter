import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../domain.dart';

part 'google_login_use_case.freezed.dart';

@Injectable()
class GoogleLoginUseCase extends BaseFutureUseCase<GoogleLoginInput, GoogleLoginOutput> {
  const GoogleLoginUseCase(this._repository);

  final Repository _repository;

  @override
  Future<GoogleLoginOutput> buildUseCase(GoogleLoginInput input) async =>
      GoogleLoginOutput(signedIn: await _repository.loginWithGoogle());
}

@freezed
abstract class GoogleLoginInput extends BaseInput with _$GoogleLoginInput {
  const GoogleLoginInput._();
  const factory GoogleLoginInput() = _GoogleLoginInput;
}

@freezed
abstract class GoogleLoginOutput extends BaseOutput with _$GoogleLoginOutput {
  const GoogleLoginOutput._();
  const factory GoogleLoginOutput({required bool signedIn}) = _GoogleLoginOutput;
}
