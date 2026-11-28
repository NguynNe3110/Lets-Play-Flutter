import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'set_my_proposal_vote_use_case.freezed.dart';

@Injectable()
class SetMyProposalVoteUseCase
    extends BaseFutureUseCase<SetMyProposalVoteInput, SetMyProposalVoteOutput> {
  const SetMyProposalVoteUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<SetMyProposalVoteOutput> buildUseCase(SetMyProposalVoteInput input) async {
    final room = await _repository.setMyProposalVote(
      roomId: input.roomId,
      proposalId: input.proposalId,
      value: input.value,
    );

    return SetMyProposalVoteOutput(room: room);
  }
}

@freezed
abstract class SetMyProposalVoteInput extends BaseInput with _$SetMyProposalVoteInput {
  const SetMyProposalVoteInput._();

  const factory SetMyProposalVoteInput({
    required String roomId,
    required String proposalId,
    required int value,
  }) = _SetMyProposalVoteInput;
}

@freezed
abstract class SetMyProposalVoteOutput extends BaseOutput with _$SetMyProposalVoteOutput {
  const SetMyProposalVoteOutput._();

  const factory SetMyProposalVoteOutput({
    required Room room,
  }) = _SetMyProposalVoteOutput;
}
