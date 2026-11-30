import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'delete_photo_comment_use_case.freezed.dart';

@Injectable()
class DeletePhotoCommentUseCase
    extends BaseFutureUseCase<DeletePhotoCommentInput, DeletePhotoCommentOutput> {
  const DeletePhotoCommentUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<DeletePhotoCommentOutput> buildUseCase(DeletePhotoCommentInput input) async {
    await _repository.deletePhotoComment(commentId: input.commentId);

    return const DeletePhotoCommentOutput();
  }
}

@freezed
abstract class DeletePhotoCommentInput extends BaseInput with _$DeletePhotoCommentInput {
  const DeletePhotoCommentInput._();

  const factory DeletePhotoCommentInput({
    required String commentId,
  }) = _DeletePhotoCommentInput;
}

@freezed
abstract class DeletePhotoCommentOutput extends BaseOutput with _$DeletePhotoCommentOutput {
  const DeletePhotoCommentOutput._();

  const factory DeletePhotoCommentOutput() = _DeletePhotoCommentOutput;
}
