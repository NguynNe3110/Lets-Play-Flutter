import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'create_proposal_use_case.freezed.dart';

@Injectable()
class CreateProposalUseCase
    extends BaseFutureUseCase<CreateProposalInput, CreateProposalOutput> {
  const CreateProposalUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<CreateProposalOutput> buildUseCase(CreateProposalInput input) async {
    final room = await _repository.createProposal(
      roomId: input.roomId,
      title: input.title,
      description: input.description,
      scheduledTime: input.scheduledTime,
      location: input.location,
      estimatedCostPerPerson: input.estimatedCostPerPerson,
      latitude: input.latitude,
      longitude: input.longitude,
    );

    return CreateProposalOutput(room: room);
  }
}

@freezed
abstract class CreateProposalInput extends BaseInput with _$CreateProposalInput {
  const CreateProposalInput._();

  const factory CreateProposalInput({
    required String roomId,
    required String title,
    String? description,
    String? scheduledTime,
    String? location,
    int? estimatedCostPerPerson,
    double? latitude,
    double? longitude,
  }) = _CreateProposalInput;
}

@freezed
abstract class CreateProposalOutput extends BaseOutput with _$CreateProposalOutput {
  const CreateProposalOutput._();

  const factory CreateProposalOutput({
    required Room room,
  }) = _CreateProposalOutput;
}
