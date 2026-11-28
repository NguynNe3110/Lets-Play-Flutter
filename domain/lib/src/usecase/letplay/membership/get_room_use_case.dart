import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_room_use_case.freezed.dart';

@Injectable()
class GetRoomUseCase
    extends BaseFutureUseCase<GetRoomInput, GetRoomOutput> {
  const GetRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<GetRoomOutput> buildUseCase(GetRoomInput input) async {
    final room = await _repository.getRoom(
      roomId: input.roomId,
    );

    return GetRoomOutput(room: room);
  }
}

@freezed
abstract class GetRoomInput extends BaseInput with _$GetRoomInput {
  const GetRoomInput._();

  const factory GetRoomInput({
    required String roomId,
  }) = _GetRoomInput;
}

@freezed
abstract class GetRoomOutput extends BaseOutput with _$GetRoomOutput {
  const GetRoomOutput._();

  const factory GetRoomOutput({
    required Room room,
  }) = _GetRoomOutput;
}
