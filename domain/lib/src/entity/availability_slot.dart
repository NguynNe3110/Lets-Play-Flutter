import 'package:freezed_annotation/freezed_annotation.dart';

import 'proposal.dart';

part 'availability_slot.freezed.dart';

/// Poll slot. `startsAt` is a timezone-free ISO local date-time.
@freezed
abstract class AvailabilitySlot with _$AvailabilitySlot {
  const factory AvailabilitySlot({
    @Default(AvailabilitySlot.defaultId) String id,
    @Default(AvailabilitySlot.defaultStartsAt) String? startsAt,
    @Default(AvailabilitySlot.defaultAvailableCount) int availableCount,
    @Default(AvailabilitySlot.defaultAvailableByMe) bool availableByMe,
    @Default(AvailabilitySlot.defaultSelected) bool selected,
    @Default(AvailabilitySlot.defaultComments) List<RoomComment> comments,
  }) = _AvailabilitySlot;

  static const defaultId = '';
  static const String? defaultStartsAt = null;
  static const defaultAvailableCount = 0;
  static const defaultAvailableByMe = false;
  static const defaultSelected = false;
  static const defaultComments = <RoomComment>[];
}
