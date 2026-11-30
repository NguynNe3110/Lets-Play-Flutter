import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'add_placement_comment_use_case.freezed.dart';

@Injectable()
class AddPlacementCommentUseCase
    extends BaseFutureUseCase<AddPlacementCommentInput, AddPlacementCommentOutput> {
  const AddPlacementCommentUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<AddPlacementCommentOutput> buildUseCase(AddPlacementCommentInput input) async {
    final comment = await _repository.addPlacementComment(
      placementId: input.placementId,
      text: input.text,
      clientMutationId: input.clientMutationId,
    );

    return AddPlacementCommentOutput(comment: comment);
  }
}

@freezed
abstract class AddPlacementCommentInput extends BaseInput with _$AddPlacementCommentInput {
  const AddPlacementCommentInput._();

  const factory AddPlacementCommentInput({
    required String placementId,
    required String text,
    required String clientMutationId,
  }) = _AddPlacementCommentInput;
}

@freezed
abstract class AddPlacementCommentOutput extends BaseOutput with _$AddPlacementCommentOutput {
  const AddPlacementCommentOutput._();

  const factory AddPlacementCommentOutput({
    required PhotoComment comment,
  }) = _AddPlacementCommentOutput;
}
