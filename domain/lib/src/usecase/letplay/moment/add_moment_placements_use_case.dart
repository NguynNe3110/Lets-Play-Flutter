import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'add_moment_placements_use_case.freezed.dart';

@Injectable()
class AddMomentPlacementsUseCase
    extends BaseFutureUseCase<AddMomentPlacementsInput, AddMomentPlacementsOutput> {
  const AddMomentPlacementsUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<AddMomentPlacementsOutput> buildUseCase(AddMomentPlacementsInput input) async {
    final receipt = await _repository.addMomentPlacements(
      momentId: input.momentId,
      clientMutationId: input.clientMutationId,
      audienceMode: input.audienceMode,
      recipientAccountIds: input.recipientAccountIds,
      roomId: input.roomId,
    );

    return AddMomentPlacementsOutput(receipt: receipt);
  }
}

@freezed
abstract class AddMomentPlacementsInput extends BaseInput with _$AddMomentPlacementsInput {
  const AddMomentPlacementsInput._();

  const factory AddMomentPlacementsInput({
    required String momentId,
    required String clientMutationId,
    PersonalAudienceMode? audienceMode,
    @Default(<String>[]) List<String> recipientAccountIds,
    String? roomId,
  }) = _AddMomentPlacementsInput;
}

@freezed
abstract class AddMomentPlacementsOutput extends BaseOutput with _$AddMomentPlacementsOutput {
  const AddMomentPlacementsOutput._();

  const factory AddMomentPlacementsOutput({
    required MomentReceipt receipt,
  }) = _AddMomentPlacementsOutput;
}
