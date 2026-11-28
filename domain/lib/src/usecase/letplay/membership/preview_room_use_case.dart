import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'preview_room_use_case.freezed.dart';

@Injectable()
class PreviewRoomUseCase
    extends BaseFutureUseCase<PreviewRoomInput, PreviewRoomOutput> {
  const PreviewRoomUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<PreviewRoomOutput> buildUseCase(PreviewRoomInput input) async {
    final roomPreview = await _repository.previewRoom(
      inviteCode: input.inviteCode,
    );

    return PreviewRoomOutput(roomPreview: roomPreview);
  }
}

@freezed
abstract class PreviewRoomInput extends BaseInput with _$PreviewRoomInput {
  const PreviewRoomInput._();

  const factory PreviewRoomInput({
    required String inviteCode,
  }) = _PreviewRoomInput;
}

@freezed
abstract class PreviewRoomOutput extends BaseOutput with _$PreviewRoomOutput {
  const PreviewRoomOutput._();

  const factory PreviewRoomOutput({
    required RoomPreview roomPreview,
  }) = _PreviewRoomOutput;
}
