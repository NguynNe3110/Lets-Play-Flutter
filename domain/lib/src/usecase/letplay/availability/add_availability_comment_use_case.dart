import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'add_availability_comment_use_case.freezed.dart';

@Injectable()
class AddAvailabilityCommentUseCase
    extends BaseFutureUseCase<AddAvailabilityCommentInput, AddAvailabilityCommentOutput> {
  const AddAvailabilityCommentUseCase(this._repository);

  final RoomAvailabilityRepository _repository;

  @protected
  @override
  Future<AddAvailabilityCommentOutput> buildUseCase(AddAvailabilityCommentInput input) async {
    final room = await _repository.addAvailabilityComment(
      roomId: input.roomId,
      slotId: input.slotId,
      content: input.content,
    );

    return AddAvailabilityCommentOutput(room: room);
  }
}

@freezed
abstract class AddAvailabilityCommentInput extends BaseInput with _$AddAvailabilityCommentInput {
  const AddAvailabilityCommentInput._();

  const factory AddAvailabilityCommentInput({
    required String roomId,
    required String slotId,
    required String content,
  }) = _AddAvailabilityCommentInput;
}

@freezed
abstract class AddAvailabilityCommentOutput extends BaseOutput with _$AddAvailabilityCommentOutput {
  const AddAvailabilityCommentOutput._();

  const factory AddAvailabilityCommentOutput({
    required Room room,
  }) = _AddAvailabilityCommentOutput;
}
