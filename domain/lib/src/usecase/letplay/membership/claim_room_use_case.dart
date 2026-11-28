import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'claim_room_use_case.freezed.dart';

@Injectable()
class ClaimRoomUseCase
    extends BaseFutureUseCase<ClaimRoomInput, ClaimRoomOutput> {
  const ClaimRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<ClaimRoomOutput> buildUseCase(ClaimRoomInput input) async {
    await _repository.claimRoom(
      roomId: input.roomId,
    );

    return const ClaimRoomOutput();
  }
}

@freezed
abstract class ClaimRoomInput extends BaseInput with _$ClaimRoomInput {
  const ClaimRoomInput._();

  const factory ClaimRoomInput({
    required String roomId,
  }) = _ClaimRoomInput;
}

@freezed
abstract class ClaimRoomOutput extends BaseOutput with _$ClaimRoomOutput {
  const ClaimRoomOutput._();

  const factory ClaimRoomOutput() = _ClaimRoomOutput;
}
