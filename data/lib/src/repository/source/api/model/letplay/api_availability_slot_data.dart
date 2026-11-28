import 'package:freezed_annotation/freezed_annotation.dart';

import 'api_proposal_data.dart';

part 'api_availability_slot_data.freezed.dart';
part 'api_availability_slot_data.g.dart';

@freezed
abstract class ApiAvailabilitySlotData with _$ApiAvailabilitySlotData {
  const ApiAvailabilitySlotData._();

  const factory ApiAvailabilitySlotData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'startsAt') String? startsAt,
    @JsonKey(name: 'availableCount') int? availableCount,
    @JsonKey(name: 'availableByMe') bool? availableByMe,
    @JsonKey(name: 'selected') bool? selected,
    @JsonKey(name: 'comments') List<ApiRoomCommentData>? comments,
  }) = _ApiAvailabilitySlotData;

  factory ApiAvailabilitySlotData.fromJson(Map<String, dynamic> json) =>
      _$ApiAvailabilitySlotDataFromJson(json);
}
