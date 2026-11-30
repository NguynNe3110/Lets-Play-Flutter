import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_room_album_use_case.freezed.dart';

@Injectable()
class GetRoomAlbumUseCase extends BaseFutureUseCase<GetRoomAlbumInput, GetRoomAlbumOutput> {
  const GetRoomAlbumUseCase(this._repository);

  final PhotoRepository _repository;

  @protected
  @override
  Future<GetRoomAlbumOutput> buildUseCase(GetRoomAlbumInput input) async {
    final album = await _repository.getRoomAlbum(roomId: input.roomId);

    return GetRoomAlbumOutput(album: album);
  }
}

@freezed
abstract class GetRoomAlbumInput extends BaseInput with _$GetRoomAlbumInput {
  const GetRoomAlbumInput._();

  const factory GetRoomAlbumInput({
    required String roomId,
  }) = _GetRoomAlbumInput;
}

@freezed
abstract class GetRoomAlbumOutput extends BaseOutput with _$GetRoomAlbumOutput {
  const GetRoomAlbumOutput._();

  const factory GetRoomAlbumOutput({
    required RoomAlbum album,
  }) = _GetRoomAlbumOutput;
}
