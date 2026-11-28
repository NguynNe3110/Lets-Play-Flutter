import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'change_room_phase_use_case.freezed.dart';

@Injectable()
class ChangeRoomPhaseUseCase
    extends BaseFutureUseCase<ChangeRoomPhaseInput, ChangeRoomPhaseOutput> {
  const ChangeRoomPhaseUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<ChangeRoomPhaseOutput> buildUseCase(ChangeRoomPhaseInput input) async {
    final room = await _repository.changeRoomPhase(
      roomId: input.roomId,
      phase: input.phase,
      selectedProposalId: input.selectedProposalId,
    );

    return ChangeRoomPhaseOutput(room: room);
  }
}

@freezed
abstract class ChangeRoomPhaseInput extends BaseInput with _$ChangeRoomPhaseInput {
  const ChangeRoomPhaseInput._();

  const factory ChangeRoomPhaseInput({
    required String roomId,
    required RoomPhase phase,
    String? selectedProposalId,
  }) = _ChangeRoomPhaseInput;
}

@freezed
abstract class ChangeRoomPhaseOutput extends BaseOutput with _$ChangeRoomPhaseOutput {
  const ChangeRoomPhaseOutput._();

  const factory ChangeRoomPhaseOutput({
    required Room room,
  }) = _ChangeRoomPhaseOutput;
}
