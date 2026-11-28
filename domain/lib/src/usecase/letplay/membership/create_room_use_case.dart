import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'create_room_use_case.freezed.dart';

@Injectable()
class CreateRoomUseCase
    extends BaseFutureUseCase<CreateRoomInput, CreateRoomOutput> {
  const CreateRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<CreateRoomOutput> buildUseCase(CreateRoomInput input) async {
    final room = await _repository.createRoom(
      requestId: input.requestId,
      guestId: input.guestId,
      displayName: input.displayName.trim(),
      roomName: input.roomName.trim(),
      eventDate: input.eventDate,
      eventTime: input.eventTime,
      region: input.region?.trim(),
    );

    return CreateRoomOutput(room: room);
  }
}

@freezed
abstract class CreateRoomInput extends BaseInput with _$CreateRoomInput {
  const CreateRoomInput._();

  const factory CreateRoomInput({
    required String requestId,
    required String guestId,
    required String displayName,
    required String roomName,
    String? eventDate,
    String? eventTime,
    String? region,
  }) = _CreateRoomInput;
}

@freezed
abstract class CreateRoomOutput extends BaseOutput with _$CreateRoomOutput {
  const CreateRoomOutput._();

  const factory CreateRoomOutput({
    required Room room,
  }) = _CreateRoomOutput;
}
