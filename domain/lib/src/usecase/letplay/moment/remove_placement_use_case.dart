import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'remove_placement_use_case.freezed.dart';

@Injectable()
class RemovePlacementUseCase
    extends BaseFutureUseCase<RemovePlacementInput, RemovePlacementOutput> {
  const RemovePlacementUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<RemovePlacementOutput> buildUseCase(RemovePlacementInput input) async {
    await _repository.removePlacement(
      placementId: input.placementId,
      reason: input.reason?.trim(),
    );

    return const RemovePlacementOutput();
  }
}

@freezed
abstract class RemovePlacementInput extends BaseInput with _$RemovePlacementInput {
  const RemovePlacementInput._();

  const factory RemovePlacementInput({
    required String placementId,
    String? reason,
  }) = _RemovePlacementInput;
}

@freezed
abstract class RemovePlacementOutput extends BaseOutput with _$RemovePlacementOutput {
  const RemovePlacementOutput._();

  const factory RemovePlacementOutput() = _RemovePlacementOutput;
}
