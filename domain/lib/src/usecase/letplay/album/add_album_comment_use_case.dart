import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'add_album_comment_use_case.freezed.dart';

@Injectable()
class AddAlbumCommentUseCase
    extends BaseFutureUseCase<AddAlbumCommentInput, AddAlbumCommentOutput> {
  const AddAlbumCommentUseCase(this._repository);

  final PhotoRepository _repository;

  @protected
  @override
  Future<AddAlbumCommentOutput> buildUseCase(AddAlbumCommentInput input) async {
    final comment = await _repository.addAlbumComment(
      albumId: input.albumId,
      text: input.text.trim(),
      clientMutationId: input.clientMutationId,
    );

    return AddAlbumCommentOutput(comment: comment);
  }
}

@freezed
abstract class AddAlbumCommentInput extends BaseInput with _$AddAlbumCommentInput {
  const AddAlbumCommentInput._();

  const factory AddAlbumCommentInput({
    required String albumId,
    required String text,
    required String clientMutationId,
  }) = _AddAlbumCommentInput;
}

@freezed
abstract class AddAlbumCommentOutput extends BaseOutput with _$AddAlbumCommentOutput {
  const AddAlbumCommentOutput._();

  const factory AddAlbumCommentOutput({
    required PhotoComment comment,
  }) = _AddAlbumCommentOutput;
}
