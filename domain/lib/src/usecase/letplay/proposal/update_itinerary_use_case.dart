import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_itinerary_use_case.freezed.dart';

@Injectable()
class UpdateItineraryUseCase
    extends BaseFutureUseCase<UpdateItineraryInput, UpdateItineraryOutput> {
  const UpdateItineraryUseCase(this._repository);

  final RoomProposalRepository _repository;

  @protected
  @override
  Future<UpdateItineraryOutput> buildUseCase(UpdateItineraryInput input) async {
    final room = await _repository.updateItinerary(
      roomId: input.roomId,
      selectedProposalIds: input.selectedProposalIds,
    );

    return UpdateItineraryOutput(room: room);
  }
}

@freezed
abstract class UpdateItineraryInput extends BaseInput with _$UpdateItineraryInput {
  const UpdateItineraryInput._();

  const factory UpdateItineraryInput({
    required String roomId,
    required List<String> selectedProposalIds,
  }) = _UpdateItineraryInput;
}

@freezed
abstract class UpdateItineraryOutput extends BaseOutput with _$UpdateItineraryOutput {
  const UpdateItineraryOutput._();

  const factory UpdateItineraryOutput({
    required Room room,
  }) = _UpdateItineraryOutput;
}
