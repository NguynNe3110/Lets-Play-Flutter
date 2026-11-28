import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_my_availability_use_case.freezed.dart';

@Injectable()
class UpdateMyAvailabilityUseCase
    extends BaseFutureUseCase<UpdateMyAvailabilityInput, UpdateMyAvailabilityOutput> {
  const UpdateMyAvailabilityUseCase(this._repository);

  final RoomAvailabilityRepository _repository;

  @protected
  @override
  Future<UpdateMyAvailabilityOutput> buildUseCase(UpdateMyAvailabilityInput input) async {
    final room = await _repository.updateMyAvailability(
      roomId: input.roomId,
      slotIds: input.slotIds,
    );

    return UpdateMyAvailabilityOutput(room: room);
  }
}

@freezed
abstract class UpdateMyAvailabilityInput extends BaseInput with _$UpdateMyAvailabilityInput {
  const UpdateMyAvailabilityInput._();

  const factory UpdateMyAvailabilityInput({
    required String roomId,
    required List<String> slotIds,
  }) = _UpdateMyAvailabilityInput;
}

@freezed
abstract class UpdateMyAvailabilityOutput extends BaseOutput with _$UpdateMyAvailabilityOutput {
  const UpdateMyAvailabilityOutput._();

  const factory UpdateMyAvailabilityOutput({
    required Room room,
  }) = _UpdateMyAvailabilityOutput;
}
