import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'toggle_photo_reaction_use_case.freezed.dart';

@Injectable()
class TogglePhotoReactionUseCase
    extends BaseFutureUseCase<TogglePhotoReactionInput, TogglePhotoReactionOutput> {
  const TogglePhotoReactionUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<TogglePhotoReactionOutput> buildUseCase(TogglePhotoReactionInput input) async {
    if (input.isRemoving) {
      await _repository.removePhotoReaction(placementId: input.placementId);
    } else {
      await _repository.setPhotoReaction(
        placementId: input.placementId,
        reaction: input.reaction,
      );
    }

    return const TogglePhotoReactionOutput();
  }
}

@freezed
abstract class TogglePhotoReactionInput extends BaseInput with _$TogglePhotoReactionInput {
  const TogglePhotoReactionInput._();

  const factory TogglePhotoReactionInput({
    required String placementId,
    required PhotoReaction reaction,
    @Default(false) bool isRemoving,
  }) = _TogglePhotoReactionInput;
}

@freezed
abstract class TogglePhotoReactionOutput extends BaseOutput with _$TogglePhotoReactionOutput {
  const TogglePhotoReactionOutput._();

  const factory TogglePhotoReactionOutput() = _TogglePhotoReactionOutput;
}
