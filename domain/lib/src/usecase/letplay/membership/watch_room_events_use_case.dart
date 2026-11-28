import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'watch_room_events_use_case.freezed.dart';

@Injectable()
class WatchRoomEventsUseCase
    extends BaseStreamUseCase<WatchRoomEventsInput, RoomEvent> {
  const WatchRoomEventsUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Stream<RoomEvent> buildUseCase(WatchRoomEventsInput input) {
    return _repository.watchRoomEvents(
      roomId: input.roomId,
      lastKnownRevision: input.lastKnownRevision,
    );
  }
}

@freezed
abstract class WatchRoomEventsInput extends BaseInput with _$WatchRoomEventsInput {
  const WatchRoomEventsInput._();

  const factory WatchRoomEventsInput({
    required String roomId,
    int? lastKnownRevision,
  }) = _WatchRoomEventsInput;
}
