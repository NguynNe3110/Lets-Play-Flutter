import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_album_photos_use_case.freezed.dart';

@Injectable()
class GetAlbumPhotosUseCase extends BaseFutureUseCase<GetAlbumPhotosInput, GetAlbumPhotosOutput> {
  const GetAlbumPhotosUseCase(this._repository);

  final PhotoRepository _repository;

  @protected
  @override
  Future<GetAlbumPhotosOutput> buildUseCase(GetAlbumPhotosInput input) async {
    final photos = await _repository.getAlbumPhotos(albumId: input.albumId);

    return GetAlbumPhotosOutput(photos: photos);
  }
}

@freezed
abstract class GetAlbumPhotosInput extends BaseInput with _$GetAlbumPhotosInput {
  const GetAlbumPhotosInput._();

  const factory GetAlbumPhotosInput({
    required String albumId,
  }) = _GetAlbumPhotosInput;
}

@freezed
abstract class GetAlbumPhotosOutput extends BaseOutput with _$GetAlbumPhotosOutput {
  const GetAlbumPhotosOutput._();

  const factory GetAlbumPhotosOutput({
    @Default(<PhotoPlacement>[]) List<PhotoPlacement> photos,
  }) = _GetAlbumPhotosOutput;
}
