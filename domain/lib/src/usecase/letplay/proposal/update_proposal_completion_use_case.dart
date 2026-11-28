import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_proposal_completion_use_case.freezed.dart';

@Injectable()
class UpdateProposalCompletionUseCase
    extends BaseFutureUseCase<UpdateProposalCompletionInput, UpdateProposalCompletionOutput> {
  const UpdateProposalCompletionUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<UpdateProposalCompletionOutput> buildUseCase(UpdateProposalCompletionInput input) async {
    final room = await _repository.updateProposalCompletion(
      roomId: input.roomId,
      proposalId: input.proposalId,
      completed: input.completed,
      skipped: input.skipped,
    );

    return UpdateProposalCompletionOutput(room: room);
  }
}

@freezed
abstract class UpdateProposalCompletionInput extends BaseInput with _$UpdateProposalCompletionInput {
  const UpdateProposalCompletionInput._();

  const factory UpdateProposalCompletionInput({
    required String roomId,
    required String proposalId,
    bool? completed,
    bool? skipped,
  }) = _UpdateProposalCompletionInput;
}

@freezed
abstract class UpdateProposalCompletionOutput extends BaseOutput with _$UpdateProposalCompletionOutput {
  const UpdateProposalCompletionOutput._();

  const factory UpdateProposalCompletionOutput({
    required Room room,
  }) = _UpdateProposalCompletionOutput;
}
