import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_availability_options_use_case.freezed.dart';

@Injectable()
class UpdateAvailabilityOptionsUseCase
    extends BaseFutureUseCase<UpdateAvailabilityOptionsInput, UpdateAvailabilityOptionsOutput> {
  const UpdateAvailabilityOptionsUseCase(this._repository);

  final RoomAvailabilityRepository _repository;

  @protected
  @override
  Future<UpdateAvailabilityOptionsOutput> buildUseCase(UpdateAvailabilityOptionsInput input) async {
    final room = await _repository.updateAvailabilityOptions(
      roomId: input.roomId,
      startsAt: input.startsAt,
      title: input.title,
    );

    return UpdateAvailabilityOptionsOutput(room: room);
  }
}

@freezed
abstract class UpdateAvailabilityOptionsInput extends BaseInput with _$UpdateAvailabilityOptionsInput {
  const UpdateAvailabilityOptionsInput._();

  const factory UpdateAvailabilityOptionsInput({
    required String roomId,
    required List<String> startsAt,
    String? title,
  }) = _UpdateAvailabilityOptionsInput;
}

@freezed
abstract class UpdateAvailabilityOptionsOutput extends BaseOutput with _$UpdateAvailabilityOptionsOutput {
  const UpdateAvailabilityOptionsOutput._();

  const factory UpdateAvailabilityOptionsOutput({
    required Room room,
  }) = _UpdateAvailabilityOptionsOutput;
}
