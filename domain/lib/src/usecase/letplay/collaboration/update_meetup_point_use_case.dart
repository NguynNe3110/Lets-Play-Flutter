import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_meetup_point_use_case.freezed.dart';

@Injectable()
class UpdateMeetupPointUseCase
    extends BaseFutureUseCase<UpdateMeetupPointInput, UpdateMeetupPointOutput> {
  const UpdateMeetupPointUseCase(this._repository);

  final RoomCollaborationRepository _repository;

  @protected
  @override
  Future<UpdateMeetupPointOutput> buildUseCase(UpdateMeetupPointInput input) async {
    await _repository.updateMeetupPoint(
      roomId: input.roomId,
      latitude: input.latitude,
      longitude: input.longitude,
    );

    return const UpdateMeetupPointOutput();
  }
}

@freezed
abstract class UpdateMeetupPointInput extends BaseInput with _$UpdateMeetupPointInput {
  const UpdateMeetupPointInput._();

  const factory UpdateMeetupPointInput({
    required String roomId,
    required double latitude,
    required double longitude,
  }) = _UpdateMeetupPointInput;
}

@freezed
abstract class UpdateMeetupPointOutput extends BaseOutput with _$UpdateMeetupPointOutput {
  const UpdateMeetupPointOutput._();

  const factory UpdateMeetupPointOutput() = _UpdateMeetupPointOutput;
}
