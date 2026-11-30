import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_album_policy_use_case.freezed.dart';

@Injectable()
class UpdateAlbumPolicyUseCase
    extends BaseFutureUseCase<UpdateAlbumPolicyInput, UpdateAlbumPolicyOutput> {
  const UpdateAlbumPolicyUseCase(this._repository);

  final PhotoRepository _repository;

  @protected
  @override
  Future<UpdateAlbumPolicyOutput> buildUseCase(UpdateAlbumPolicyInput input) async {
    final album = await _repository.updateAlbumPolicy(
      albumId: input.albumId,
      mode: input.mode,
      windowHours: input.windowHours,
    );

    return UpdateAlbumPolicyOutput(album: album);
  }
}

@freezed
abstract class UpdateAlbumPolicyInput extends BaseInput with _$UpdateAlbumPolicyInput {
  const UpdateAlbumPolicyInput._();

  const factory UpdateAlbumPolicyInput({
    required String albumId,
    required AlbumPolicyMode mode,
    int? windowHours,
  }) = _UpdateAlbumPolicyInput;
}

@freezed
abstract class UpdateAlbumPolicyOutput extends BaseOutput with _$UpdateAlbumPolicyOutput {
  const UpdateAlbumPolicyOutput._();

  const factory UpdateAlbumPolicyOutput({
    required RoomAlbum album,
  }) = _UpdateAlbumPolicyOutput;
}
