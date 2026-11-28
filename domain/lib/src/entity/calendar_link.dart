import 'package:freezed_annotation/freezed_annotation.dart';

part 'calendar_link.freezed.dart';

@freezed
abstract class CalendarLink with _$CalendarLink {
  const factory CalendarLink({
    @Default(CalendarLink.defaultEventId) String? eventId,
  }) = _CalendarLink;

  static const String? defaultEventId = null;
}
