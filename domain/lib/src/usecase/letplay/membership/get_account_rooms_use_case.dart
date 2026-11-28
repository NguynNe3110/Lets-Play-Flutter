import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_account_rooms_use_case.freezed.dart';

@Injectable()
class GetAccountRoomsUseCase
    extends BaseFutureUseCase<GetAccountRoomsInput, GetAccountRoomsOutput> {
  const GetAccountRoomsUseCase(this._repository);

  final RoomMembershipRepository _repository;

  @protected
  @override
  Future<GetAccountRoomsOutput> buildUseCase(GetAccountRoomsInput input) async {
    final rooms = await _repository.getAccountRooms();

    return GetAccountRoomsOutput(rooms: rooms);
  }
}

@freezed
abstract class GetAccountRoomsInput extends BaseInput with _$GetAccountRoomsInput {
  const GetAccountRoomsInput._();

  const factory GetAccountRoomsInput() = _GetAccountRoomsInput;
}

@freezed
abstract class GetAccountRoomsOutput extends BaseOutput with _$GetAccountRoomsOutput {
  const GetAccountRoomsOutput._();

  const factory GetAccountRoomsOutput({
    required List<AccountRoom> rooms,
  }) = _GetAccountRoomsOutput;
}
