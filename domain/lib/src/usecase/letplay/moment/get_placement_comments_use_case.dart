import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_placement_comments_use_case.freezed.dart';

@Injectable()
class GetPlacementCommentsUseCase
    extends BaseFutureUseCase<GetPlacementCommentsInput, GetPlacementCommentsOutput> {
  const GetPlacementCommentsUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<GetPlacementCommentsOutput> buildUseCase(GetPlacementCommentsInput input) async {
    final comments = await _repository.getPlacementComments(
      placementId: input.placementId,
    );

    return GetPlacementCommentsOutput(comments: comments);
  }
}

@freezed
abstract class GetPlacementCommentsInput extends BaseInput with _$GetPlacementCommentsInput {
  const GetPlacementCommentsInput._();

  const factory GetPlacementCommentsInput({
    required String placementId,
  }) = _GetPlacementCommentsInput;
}

@freezed
abstract class GetPlacementCommentsOutput extends BaseOutput with _$GetPlacementCommentsOutput {
  const GetPlacementCommentsOutput._();

  const factory GetPlacementCommentsOutput({
    required List<PhotoComment> comments,
  }) = _GetPlacementCommentsOutput;
}
