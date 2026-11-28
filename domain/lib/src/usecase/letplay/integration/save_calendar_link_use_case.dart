import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'save_calendar_link_use_case.freezed.dart';

@Injectable()
class SaveCalendarLinkUseCase
    extends BaseFutureUseCase<SaveCalendarLinkInput, SaveCalendarLinkOutput> {
  const SaveCalendarLinkUseCase(this._repository);

  final RoomIntegrationRepository _repository;

  @protected
  @override
  Future<SaveCalendarLinkOutput> buildUseCase(SaveCalendarLinkInput input) async {
    await _repository.saveCalendarLink(
      roomId: input.roomId,
      eventId: input.eventId,
    );

    return const SaveCalendarLinkOutput();
  }
}

@freezed
abstract class SaveCalendarLinkInput extends BaseInput with _$SaveCalendarLinkInput {
  const SaveCalendarLinkInput._();

  const factory SaveCalendarLinkInput({
    required String roomId,
    required String eventId,
  }) = _SaveCalendarLinkInput;
}

@freezed
abstract class SaveCalendarLinkOutput extends BaseOutput with _$SaveCalendarLinkOutput {
  const SaveCalendarLinkOutput._();

  const factory SaveCalendarLinkOutput() = _SaveCalendarLinkOutput;
}
