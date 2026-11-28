import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_room_collaboration_use_case.freezed.dart';

@Injectable()
class GetRoomCollaborationUseCase
    extends BaseFutureUseCase<GetRoomCollaborationInput, GetRoomCollaborationOutput> {
  const GetRoomCollaborationUseCase(this._repository);

  final RoomCollaborationRepository _repository;

  @protected
  @override
  Future<GetRoomCollaborationOutput> buildUseCase(GetRoomCollaborationInput input) async {
    final collaboration = await _repository.getRoomCollaboration(
      roomId: input.roomId,
    );

    return GetRoomCollaborationOutput(collaboration: collaboration);
  }
}

@freezed
abstract class GetRoomCollaborationInput extends BaseInput with _$GetRoomCollaborationInput {
  const GetRoomCollaborationInput._();

  const factory GetRoomCollaborationInput({
    required String roomId,
  }) = _GetRoomCollaborationInput;
}

@freezed
abstract class GetRoomCollaborationOutput extends BaseOutput with _$GetRoomCollaborationOutput {
  const GetRoomCollaborationOutput._();

  const factory GetRoomCollaborationOutput({
    required RoomCollaboration collaboration,
  }) = _GetRoomCollaborationOutput;
}
