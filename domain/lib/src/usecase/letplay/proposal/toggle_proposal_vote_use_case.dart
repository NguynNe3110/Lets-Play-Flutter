import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'toggle_proposal_vote_use_case.freezed.dart';

@Injectable()
class ToggleProposalVoteUseCase
    extends BaseFutureUseCase<ToggleProposalVoteInput, ToggleProposalVoteOutput> {
  const ToggleProposalVoteUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<ToggleProposalVoteOutput> buildUseCase(ToggleProposalVoteInput input) async {
    final room = await _repository.toggleProposalVote(
      roomId: input.roomId,
      proposalId: input.proposalId,
    );

    return ToggleProposalVoteOutput(room: room);
  }
}

@freezed
abstract class ToggleProposalVoteInput extends BaseInput with _$ToggleProposalVoteInput {
  const ToggleProposalVoteInput._();

  const factory ToggleProposalVoteInput({
    required String roomId,
    required String proposalId,
  }) = _ToggleProposalVoteInput;
}

@freezed
abstract class ToggleProposalVoteOutput extends BaseOutput with _$ToggleProposalVoteOutput {
  const ToggleProposalVoteOutput._();

  const factory ToggleProposalVoteOutput({
    required Room room,
  }) = _ToggleProposalVoteOutput;
}
