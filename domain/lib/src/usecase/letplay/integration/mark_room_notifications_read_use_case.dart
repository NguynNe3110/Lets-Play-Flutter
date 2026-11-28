import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'mark_room_notifications_read_use_case.freezed.dart';

@Injectable()
class MarkRoomNotificationsReadUseCase
    extends BaseFutureUseCase<MarkRoomNotificationsReadInput, MarkRoomNotificationsReadOutput> {
  const MarkRoomNotificationsReadUseCase(this._repository);

  final RoomIntegrationRepository _repository;

  @protected
  @override
  Future<MarkRoomNotificationsReadOutput> buildUseCase(MarkRoomNotificationsReadInput input) async {
    await _repository.markRoomNotificationsRead(
      roomId: input.roomId,
    );

    return const MarkRoomNotificationsReadOutput();
  }
}

@freezed
abstract class MarkRoomNotificationsReadInput extends BaseInput with _$MarkRoomNotificationsReadInput {
  const MarkRoomNotificationsReadInput._();

  const factory MarkRoomNotificationsReadInput({
    required String roomId,
  }) = _MarkRoomNotificationsReadInput;
}

@freezed
abstract class MarkRoomNotificationsReadOutput extends BaseOutput with _$MarkRoomNotificationsReadOutput {
  const MarkRoomNotificationsReadOutput._();

  const factory MarkRoomNotificationsReadOutput() = _MarkRoomNotificationsReadOutput;
}
