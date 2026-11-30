import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'delete_album_comment_use_case.freezed.dart';

@Injectable()
class DeleteAlbumCommentUseCase
    extends BaseFutureUseCase<DeleteAlbumCommentInput, DeleteAlbumCommentOutput> {
  const DeleteAlbumCommentUseCase(this._repository);

  final PhotoRepository _repository;

  @protected
  @override
  Future<DeleteAlbumCommentOutput> buildUseCase(DeleteAlbumCommentInput input) async {
    await _repository.deleteAlbumComment(commentId: input.commentId);

    return const DeleteAlbumCommentOutput();
  }
}

@freezed
abstract class DeleteAlbumCommentInput extends BaseInput with _$DeleteAlbumCommentInput {
  const DeleteAlbumCommentInput._();

  const factory DeleteAlbumCommentInput({
    required String commentId,
  }) = _DeleteAlbumCommentInput;
}

@freezed
abstract class DeleteAlbumCommentOutput extends BaseOutput with _$DeleteAlbumCommentOutput {
  const DeleteAlbumCommentOutput._();

  const factory DeleteAlbumCommentOutput() = _DeleteAlbumCommentOutput;
}
