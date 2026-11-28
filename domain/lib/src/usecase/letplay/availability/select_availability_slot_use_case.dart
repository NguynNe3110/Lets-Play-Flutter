import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'select_availability_slot_use_case.freezed.dart';

@Injectable()
class SelectAvailabilitySlotUseCase
    extends BaseFutureUseCase<SelectAvailabilitySlotInput, SelectAvailabilitySlotOutput> {
  const SelectAvailabilitySlotUseCase(this._repository);

  final RoomAvailabilityRepository _repository;

  @protected
  @override
  Future<SelectAvailabilitySlotOutput> buildUseCase(SelectAvailabilitySlotInput input) async {
    final room = await _repository.selectAvailabilitySlot(
      roomId: input.roomId,
      slotId: input.slotId,
    );

    return SelectAvailabilitySlotOutput(room: room);
  }
}

@freezed
abstract class SelectAvailabilitySlotInput extends BaseInput with _$SelectAvailabilitySlotInput {
  const SelectAvailabilitySlotInput._();

  const factory SelectAvailabilitySlotInput({
    required String roomId,
    required String slotId,
  }) = _SelectAvailabilitySlotInput;
}

@freezed
abstract class SelectAvailabilitySlotOutput extends BaseOutput with _$SelectAvailabilitySlotOutput {
  const SelectAvailabilitySlotOutput._();

  const factory SelectAvailabilitySlotOutput({
    required Room room,
  }) = _SelectAvailabilitySlotOutput;
}
