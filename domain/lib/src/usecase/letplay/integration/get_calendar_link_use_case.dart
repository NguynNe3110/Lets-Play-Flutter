import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_calendar_link_use_case.freezed.dart';

@Injectable()
class GetCalendarLinkUseCase
    extends BaseFutureUseCase<GetCalendarLinkInput, GetCalendarLinkOutput> {
  const GetCalendarLinkUseCase(this._repository);

  final RoomIntegrationRepository _repository;

  @protected
  @override
  Future<GetCalendarLinkOutput> buildUseCase(GetCalendarLinkInput input) async {
    final calendarLink = await _repository.getCalendarLink(
      roomId: input.roomId,
    );

    return GetCalendarLinkOutput(calendarLink: calendarLink);
  }
}

@freezed
abstract class GetCalendarLinkInput extends BaseInput with _$GetCalendarLinkInput {
  const GetCalendarLinkInput._();

  const factory GetCalendarLinkInput({
    required String roomId,
  }) = _GetCalendarLinkInput;
}

@freezed
abstract class GetCalendarLinkOutput extends BaseOutput with _$GetCalendarLinkOutput {
  const GetCalendarLinkOutput._();

  const factory GetCalendarLinkOutput({
    required CalendarLink? calendarLink,
  }) = _GetCalendarLinkOutput;
}
