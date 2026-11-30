import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';
import 'rooms_state.dart';

part 'rooms_event.freezed.dart';

abstract class RoomsEvent extends BaseBlocEvent {
  const RoomsEvent();
}

@freezed
abstract class RoomsPageInitiated extends RoomsEvent with _$RoomsPageInitiated {
  const RoomsPageInitiated._();

  const factory RoomsPageInitiated() = _RoomsPageInitiated;
}

@freezed
abstract class RoomsRefreshed extends RoomsEvent with _$RoomsRefreshed {
  const RoomsRefreshed._();

  const factory RoomsRefreshed() = _RoomsRefreshed;
}

@freezed
abstract class RoomsFilterChanged extends RoomsEvent with _$RoomsFilterChanged {
  const RoomsFilterChanged._();

  const factory RoomsFilterChanged({
    required RoomsFilter filter,
  }) = _RoomsFilterChanged;
}

@freezed
abstract class RoomsCreateSubmitted extends RoomsEvent with _$RoomsCreateSubmitted {
  const RoomsCreateSubmitted._();

  const factory RoomsCreateSubmitted({
    required String roomName,
    required String displayName,
    String? region,
    String? eventDate,
    String? eventTime,
  }) = _RoomsCreateSubmitted;
}

@freezed
abstract class RoomsNavigationHandled extends RoomsEvent with _$RoomsNavigationHandled {
  const RoomsNavigationHandled._();

  const factory RoomsNavigationHandled() = _RoomsNavigationHandled;
}
