import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'delete_proposal_use_case.freezed.dart';

@Injectable()
class DeleteProposalUseCase
    extends BaseFutureUseCase<DeleteProposalInput, DeleteProposalOutput> {
  const DeleteProposalUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<DeleteProposalOutput> buildUseCase(DeleteProposalInput input) async {
    final room = await _repository.deleteProposal(
      roomId: input.roomId,
      proposalId: input.proposalId,
    );

    return DeleteProposalOutput(room: room);
  }
}

@freezed
abstract class DeleteProposalInput extends BaseInput with _$DeleteProposalInput {
  const DeleteProposalInput._();

  const factory DeleteProposalInput({
    required String roomId,
    required String proposalId,
  }) = _DeleteProposalInput;
}

@freezed
abstract class DeleteProposalOutput extends BaseOutput with _$DeleteProposalOutput {
  const DeleteProposalOutput._();

  const factory DeleteProposalOutput({
    required Room room,
  }) = _DeleteProposalOutput;
}
