import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_block_status_use_case.freezed.dart';

@Injectable()
class UpdateBlockStatusUseCase
    extends BaseFutureUseCase<UpdateBlockStatusInput, UpdateBlockStatusOutput> {
  const UpdateBlockStatusUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<UpdateBlockStatusOutput> buildUseCase(UpdateBlockStatusInput input) async {
    if (input.block) {
      await _repository.blockUser(userId: input.userId);
    } else {
      await _repository.unblockUser(userId: input.userId);
    }

    return const UpdateBlockStatusOutput();
  }
}

@freezed
abstract class UpdateBlockStatusInput extends BaseInput with _$UpdateBlockStatusInput {
  const UpdateBlockStatusInput._();

  const factory UpdateBlockStatusInput({
    required String userId,
    required bool block,
  }) = _UpdateBlockStatusInput;
}

@freezed
abstract class UpdateBlockStatusOutput extends BaseOutput with _$UpdateBlockStatusOutput {
  const UpdateBlockStatusOutput._();

  const factory UpdateBlockStatusOutput() = _UpdateBlockStatusOutput;
}
