import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_room_plan_use_case.freezed.dart';

@Injectable()
class UpdateRoomPlanUseCase
    extends BaseFutureUseCase<UpdateRoomPlanInput, UpdateRoomPlanOutput> {
  const UpdateRoomPlanUseCase(this._repository);

  final RoomCollaborationRepository _repository;

  @protected
  @override
  Future<UpdateRoomPlanOutput> buildUseCase(UpdateRoomPlanInput input) async {
    final room = await _repository.updateRoomPlan(
      roomId: input.roomId,
      name: input.name,
      eventDate: input.eventDate,
      eventTime: input.eventTime,
      region: input.region,
      notes: input.notes,
      latitude: input.latitude,
      longitude: input.longitude,
      weatherFallback: input.weatherFallback,
      cancelled: input.cancelled,
    );

    return UpdateRoomPlanOutput(room: room);
  }
}

@freezed
abstract class UpdateRoomPlanInput extends BaseInput with _$UpdateRoomPlanInput {
  const UpdateRoomPlanInput._();

  const factory UpdateRoomPlanInput({
    required String roomId,
    String? name,
    String? eventDate,
    String? eventTime,
    String? region,
    String? notes,
    double? latitude,
    double? longitude,
    String? weatherFallback,
    bool? cancelled,
  }) = _UpdateRoomPlanInput;
}

@freezed
abstract class UpdateRoomPlanOutput extends BaseOutput with _$UpdateRoomPlanOutput {
  const UpdateRoomPlanOutput._();

  const factory UpdateRoomPlanOutput({
    required Room room,
  }) = _UpdateRoomPlanOutput;
}
