import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'remove_room_member_use_case.freezed.dart';

@Injectable()
class RemoveRoomMemberUseCase
    extends BaseFutureUseCase<RemoveRoomMemberInput, RemoveRoomMemberOutput> {
  const RemoveRoomMemberUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<RemoveRoomMemberOutput> buildUseCase(RemoveRoomMemberInput input) async {
    await _repository.removeRoomMember(
      roomId: input.roomId,
      membershipId: input.membershipId,
    );

    return const RemoveRoomMemberOutput();
  }
}

@freezed
abstract class RemoveRoomMemberInput extends BaseInput with _$RemoveRoomMemberInput {
  const RemoveRoomMemberInput._();

  const factory RemoveRoomMemberInput({
    required String roomId,
    required String membershipId,
  }) = _RemoveRoomMemberInput;
}

@freezed
abstract class RemoveRoomMemberOutput extends BaseOutput with _$RemoveRoomMemberOutput {
  const RemoveRoomMemberOutput._();

  const factory RemoveRoomMemberOutput() = _RemoveRoomMemberOutput;
}
