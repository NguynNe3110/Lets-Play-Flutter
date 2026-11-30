import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_my_moments_use_case.freezed.dart';

@Injectable()
class GetMyMomentsUseCase extends BaseFutureUseCase<GetMyMomentsInput, GetMyMomentsOutput> {
  const GetMyMomentsUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<GetMyMomentsOutput> buildUseCase(GetMyMomentsInput input) async {
    final moments = await _repository.getMyMoments();

    return GetMyMomentsOutput(moments: moments);
  }
}

@freezed
abstract class GetMyMomentsInput extends BaseInput with _$GetMyMomentsInput {
  const GetMyMomentsInput._();

  const factory GetMyMomentsInput() = _GetMyMomentsInput;
}

@freezed
abstract class GetMyMomentsOutput extends BaseOutput with _$GetMyMomentsOutput {
  const GetMyMomentsOutput._();

  const factory GetMyMomentsOutput({
    @Default(<Moment>[]) List<Moment> moments,
  }) = _GetMyMomentsOutput;
}
