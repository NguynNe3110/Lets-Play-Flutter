import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_calendar_link_data.freezed.dart';
part 'api_calendar_link_data.g.dart';

@freezed
abstract class ApiCalendarLinkData with _$ApiCalendarLinkData {
  const ApiCalendarLinkData._();

  const factory ApiCalendarLinkData({
    @JsonKey(name: 'eventId') String? eventId,
  }) = _ApiCalendarLinkData;

  factory ApiCalendarLinkData.fromJson(Map<String, dynamic> json) =>
      _$ApiCalendarLinkDataFromJson(json);
}
