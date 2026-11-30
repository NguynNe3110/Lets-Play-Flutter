import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_my_account_use_case.freezed.dart';

@Injectable()
class GetMyAccountUseCase extends BaseFutureUseCase<GetMyAccountInput, GetMyAccountOutput> {
  const GetMyAccountUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<GetMyAccountOutput> buildUseCase(GetMyAccountInput input) async {
    final account = await _repository.getCurrentAccount();

    return GetMyAccountOutput(account: account);
  }
}

@freezed
abstract class GetMyAccountInput extends BaseInput with _$GetMyAccountInput {
  const GetMyAccountInput._();

  const factory GetMyAccountInput() = _GetMyAccountInput;
}

@freezed
abstract class GetMyAccountOutput extends BaseOutput with _$GetMyAccountOutput {
  const GetMyAccountOutput._();

  const factory GetMyAccountOutput({
    Account? account,
  }) = _GetMyAccountOutput;
}
