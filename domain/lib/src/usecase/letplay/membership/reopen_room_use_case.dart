import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'reopen_room_use_case.freezed.dart';

@Injectable()
class ReopenRoomUseCase
    extends BaseFutureUseCase<ReopenRoomInput, ReopenRoomOutput> {
  const ReopenRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<ReopenRoomOutput> buildUseCase(ReopenRoomInput input) async {
    final room = await _repository.reopenRoom(
      roomId: input.roomId,
    );

    return ReopenRoomOutput(room: room);
  }
}

@freezed
abstract class ReopenRoomInput extends BaseInput with _$ReopenRoomInput {
  const ReopenRoomInput._();

  const factory ReopenRoomInput({
    required String roomId,
  }) = _ReopenRoomInput;
}

@freezed
abstract class ReopenRoomOutput extends BaseOutput with _$ReopenRoomOutput {
  const ReopenRoomOutput._();

  const factory ReopenRoomOutput({
    required Room room,
  }) = _ReopenRoomOutput;
}
