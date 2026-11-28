import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'end_room_use_case.freezed.dart';

@Injectable()
class EndRoomUseCase
    extends BaseFutureUseCase<EndRoomInput, EndRoomOutput> {
  const EndRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<EndRoomOutput> buildUseCase(EndRoomInput input) async {
    final room = await _repository.endRoom(
      roomId: input.roomId,
    );

    return EndRoomOutput(room: room);
  }
}

@freezed
abstract class EndRoomInput extends BaseInput with _$EndRoomInput {
  const EndRoomInput._();

  const factory EndRoomInput({
    required String roomId,
  }) = _EndRoomInput;
}

@freezed
abstract class EndRoomOutput extends BaseOutput with _$EndRoomOutput {
  const EndRoomOutput._();

  const factory EndRoomOutput({
    required Room room,
  }) = _EndRoomOutput;
}
