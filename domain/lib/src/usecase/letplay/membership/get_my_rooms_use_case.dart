import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_my_rooms_use_case.freezed.dart';

@Injectable()
class GetMyRoomsUseCase
    extends BaseFutureUseCase<GetMyRoomsInput, GetMyRoomsOutput> {
  const GetMyRoomsUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<GetMyRoomsOutput> buildUseCase(GetMyRoomsInput input) async {
    final rooms = await _repository.getMyRooms();

    return GetMyRoomsOutput(rooms: rooms);
  }
}

@freezed
abstract class GetMyRoomsInput extends BaseInput with _$GetMyRoomsInput {
  const GetMyRoomsInput._();

  const factory GetMyRoomsInput() = _GetMyRoomsInput;
}

@freezed
abstract class GetMyRoomsOutput extends BaseOutput with _$GetMyRoomsOutput {
  const GetMyRoomsOutput._();

  const factory GetMyRoomsOutput({
    required List<MyRoom> rooms,
  }) = _GetMyRoomsOutput;
}
