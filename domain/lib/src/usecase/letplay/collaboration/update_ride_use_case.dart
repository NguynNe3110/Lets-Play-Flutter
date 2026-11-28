import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_ride_use_case.freezed.dart';

@Injectable()
class UpdateRideUseCase
    extends BaseFutureUseCase<UpdateRideInput, UpdateRideOutput> {
  const UpdateRideUseCase(this._repository);

  final RoomCollaborationRepository _repository;

  @protected
  @override
  Future<UpdateRideOutput> buildUseCase(UpdateRideInput input) async {
    await _repository.updateRide(
      roomId: input.roomId,
      hasVehicle: input.hasVehicle,
      seatsAvailable: input.seatsAvailable,
      pickupArea: input.pickupArea,
      note: input.note,
    );

    return const UpdateRideOutput();
  }
}

@freezed
abstract class UpdateRideInput extends BaseInput with _$UpdateRideInput {
  const UpdateRideInput._();

  const factory UpdateRideInput({
    required String roomId,
    required bool hasVehicle,
    required int seatsAvailable,
    String? pickupArea,
    String? note,
  }) = _UpdateRideInput;
}

@freezed
abstract class UpdateRideOutput extends BaseOutput with _$UpdateRideOutput {
  const UpdateRideOutput._();

  const factory UpdateRideOutput() = _UpdateRideOutput;
}
