import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_album_comments_use_case.freezed.dart';

@Injectable()
class GetAlbumCommentsUseCase
    extends BaseFutureUseCase<GetAlbumCommentsInput, GetAlbumCommentsOutput> {
  const GetAlbumCommentsUseCase(this._repository);

  final PhotoRepository _repository;

  @protected
  @override
  Future<GetAlbumCommentsOutput> buildUseCase(GetAlbumCommentsInput input) async {
    final comments = await _repository.getAlbumComments(albumId: input.albumId);

    return GetAlbumCommentsOutput(comments: comments);
  }
}

@freezed
abstract class GetAlbumCommentsInput extends BaseInput with _$GetAlbumCommentsInput {
  const GetAlbumCommentsInput._();

  const factory GetAlbumCommentsInput({
    required String albumId,
  }) = _GetAlbumCommentsInput;
}

@freezed
abstract class GetAlbumCommentsOutput extends BaseOutput with _$GetAlbumCommentsOutput {
  const GetAlbumCommentsOutput._();

  const factory GetAlbumCommentsOutput({
    @Default(<PhotoComment>[]) List<PhotoComment> comments,
  }) = _GetAlbumCommentsOutput;
}
