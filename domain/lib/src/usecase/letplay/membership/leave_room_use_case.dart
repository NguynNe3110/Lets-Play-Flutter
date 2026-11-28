import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'leave_room_use_case.freezed.dart';

@Injectable()
class LeaveRoomUseCase
    extends BaseFutureUseCase<LeaveRoomInput, LeaveRoomOutput> {
  const LeaveRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<LeaveRoomOutput> buildUseCase(LeaveRoomInput input) async {
    await _repository.leaveRoom(
      roomId: input.roomId,
    );

    return const LeaveRoomOutput();
  }
}

@freezed
abstract class LeaveRoomInput extends BaseInput with _$LeaveRoomInput {
  const LeaveRoomInput._();

  const factory LeaveRoomInput({
    required String roomId,
  }) = _LeaveRoomInput;
}

@freezed
abstract class LeaveRoomOutput extends BaseOutput with _$LeaveRoomOutput {
  const LeaveRoomOutput._();

  const factory LeaveRoomOutput() = _LeaveRoomOutput;
}
