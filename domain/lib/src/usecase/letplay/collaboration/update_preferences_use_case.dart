import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_preferences_use_case.freezed.dart';

@Injectable()
class UpdatePreferencesUseCase
    extends BaseFutureUseCase<UpdatePreferencesInput, UpdatePreferencesOutput> {
  const UpdatePreferencesUseCase(this._repository);

  final RoomCollaborationRepository _repository;

  @protected
  @override
  Future<UpdatePreferencesOutput> buildUseCase(UpdatePreferencesInput input) async {
    await _repository.updatePreferences(
      roomId: input.roomId,
      preferences: input.preferences,
      budgetMin: input.budgetMin,
      budgetMax: input.budgetMax,
    );

    return const UpdatePreferencesOutput();
  }
}

@freezed
abstract class UpdatePreferencesInput extends BaseInput with _$UpdatePreferencesInput {
  const UpdatePreferencesInput._();

  const factory UpdatePreferencesInput({
    required String roomId,
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  }) = _UpdatePreferencesInput;
}

@freezed
abstract class UpdatePreferencesOutput extends BaseOutput with _$UpdatePreferencesOutput {
  const UpdatePreferencesOutput._();

  const factory UpdatePreferencesOutput() = _UpdatePreferencesOutput;
}
