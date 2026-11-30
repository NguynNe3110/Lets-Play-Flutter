import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'delete_moment_use_case.freezed.dart';

@Injectable()
class DeleteMomentUseCase extends BaseFutureUseCase<DeleteMomentInput, DeleteMomentOutput> {
  const DeleteMomentUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<DeleteMomentOutput> buildUseCase(DeleteMomentInput input) async {
    await _repository.deleteMoment(momentId: input.momentId);

    return const DeleteMomentOutput();
  }
}

@freezed
abstract class DeleteMomentInput extends BaseInput with _$DeleteMomentInput {
  const DeleteMomentInput._();

  const factory DeleteMomentInput({
    required String momentId,
  }) = _DeleteMomentInput;
}

@freezed
abstract class DeleteMomentOutput extends BaseOutput with _$DeleteMomentOutput {
  const DeleteMomentOutput._();

  const factory DeleteMomentOutput() = _DeleteMomentOutput;
}
