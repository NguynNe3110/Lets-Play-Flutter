import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'add_proposal_comment_use_case.freezed.dart';

@Injectable()
class AddProposalCommentUseCase
    extends BaseFutureUseCase<AddProposalCommentInput, AddProposalCommentOutput> {
  const AddProposalCommentUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<AddProposalCommentOutput> buildUseCase(AddProposalCommentInput input) async {
    final room = await _repository.addProposalComment(
      roomId: input.roomId,
      proposalId: input.proposalId,
      content: input.content,
    );

    return AddProposalCommentOutput(room: room);
  }
}

@freezed
abstract class AddProposalCommentInput extends BaseInput with _$AddProposalCommentInput {
  const AddProposalCommentInput._();

  const factory AddProposalCommentInput({
    required String roomId,
    required String proposalId,
    required String content,
  }) = _AddProposalCommentInput;
}

@freezed
abstract class AddProposalCommentOutput extends BaseOutput with _$AddProposalCommentOutput {
  const AddProposalCommentOutput._();

  const factory AddProposalCommentOutput({
    required Room room,
  }) = _AddProposalCommentOutput;
}
