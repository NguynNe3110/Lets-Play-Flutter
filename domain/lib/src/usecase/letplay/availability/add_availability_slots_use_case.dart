import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'add_availability_slots_use_case.freezed.dart';

@Injectable()
class AddAvailabilitySlotsUseCase
    extends BaseFutureUseCase<AddAvailabilitySlotsInput, AddAvailabilitySlotsOutput> {
  const AddAvailabilitySlotsUseCase(this._repository);

  final RoomAvailabilityRepository _repository;

  @protected
  @override
  Future<AddAvailabilitySlotsOutput> buildUseCase(AddAvailabilitySlotsInput input) async {
    final room = await _repository.addAvailabilitySlots(
      roomId: input.roomId,
      startsAt: input.startsAt,
    );

    return AddAvailabilitySlotsOutput(room: room);
  }
}

@freezed
abstract class AddAvailabilitySlotsInput extends BaseInput with _$AddAvailabilitySlotsInput {
  const AddAvailabilitySlotsInput._();

  const factory AddAvailabilitySlotsInput({
    required String roomId,
    required List<String> startsAt,
  }) = _AddAvailabilitySlotsInput;
}

@freezed
abstract class AddAvailabilitySlotsOutput extends BaseOutput with _$AddAvailabilitySlotsOutput {
  const AddAvailabilitySlotsOutput._();

  const factory AddAvailabilitySlotsOutput({
    required Room room,
  }) = _AddAvailabilitySlotsOutput;
}
