import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'join_room_use_case.freezed.dart';

@Injectable()
class JoinRoomUseCase
    extends BaseFutureUseCase<JoinRoomInput, JoinRoomOutput> {
  const JoinRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<JoinRoomOutput> buildUseCase(JoinRoomInput input) async {
    final room = await _repository.joinRoom(
      guestId: input.guestId,
      displayName: input.displayName,
      inviteCode: input.inviteCode,
    );

    return JoinRoomOutput(room: room);
  }
}

@freezed
abstract class JoinRoomInput extends BaseInput with _$JoinRoomInput {
  const JoinRoomInput._();

  const factory JoinRoomInput({
    required String guestId,
    required String displayName,
    required String inviteCode,
  }) = _JoinRoomInput;
}

@freezed
abstract class JoinRoomOutput extends BaseOutput with _$JoinRoomOutput {
  const JoinRoomOutput._();

  const factory JoinRoomOutput({
    required Room room,
  }) = _JoinRoomOutput;
}
