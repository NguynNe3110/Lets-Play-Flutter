import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_attendance_use_case.freezed.dart';

@Injectable()
class UpdateAttendanceUseCase
    extends BaseFutureUseCase<UpdateAttendanceInput, UpdateAttendanceOutput> {
  const UpdateAttendanceUseCase(this._repository);

  final RoomCollaborationRepository _repository;

  @protected
  @override
  Future<UpdateAttendanceOutput> buildUseCase(UpdateAttendanceInput input) async {
    final room = await _repository.updateAttendance(
      roomId: input.roomId,
      status: input.status,
    );

    return UpdateAttendanceOutput(room: room);
  }
}

@freezed
abstract class UpdateAttendanceInput extends BaseInput with _$UpdateAttendanceInput {
  const UpdateAttendanceInput._();

  const factory UpdateAttendanceInput({
    required String roomId,
    required AttendanceStatus status,
  }) = _UpdateAttendanceInput;
}

@freezed
abstract class UpdateAttendanceOutput extends BaseOutput with _$UpdateAttendanceOutput {
  const UpdateAttendanceOutput._();

  const factory UpdateAttendanceOutput({
    required Room room,
  }) = _UpdateAttendanceOutput;
}
