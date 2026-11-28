import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_proposal_use_case.freezed.dart';

@Injectable()
class UpdateProposalUseCase
    extends BaseFutureUseCase<UpdateProposalInput, UpdateProposalOutput> {
  const UpdateProposalUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<UpdateProposalOutput> buildUseCase(UpdateProposalInput input) async {
    final room = await _repository.updateProposal(
      roomId: input.roomId,
      proposalId: input.proposalId,
      title: input.title,
      description: input.description,
      scheduledTime: input.scheduledTime,
      location: input.location,
      estimatedCostPerPerson: input.estimatedCostPerPerson,
      latitude: input.latitude,
      longitude: input.longitude,
    );

    return UpdateProposalOutput(room: room);
  }
}

@freezed
abstract class UpdateProposalInput extends BaseInput with _$UpdateProposalInput {
  const UpdateProposalInput._();

  const factory UpdateProposalInput({
    required String roomId,
    required String proposalId,
    required String title,
    String? description,
    String? scheduledTime,
    String? location,
    int? estimatedCostPerPerson,
    double? latitude,
    double? longitude,
  }) = _UpdateProposalInput;
}

@freezed
abstract class UpdateProposalOutput extends BaseOutput with _$UpdateProposalOutput {
  const UpdateProposalOutput._();

  const factory UpdateProposalOutput({
    required Room room,
  }) = _UpdateProposalOutput;
}
