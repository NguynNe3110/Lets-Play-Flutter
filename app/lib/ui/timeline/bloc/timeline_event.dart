import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'timeline_event.freezed.dart';

abstract class TimelineEvent extends BaseBlocEvent {
  const TimelineEvent();
}

@freezed
abstract class TimelineInitiated extends TimelineEvent with _$TimelineInitiated {
  const TimelineInitiated._();

  const factory TimelineInitiated() = _TimelineInitiated;
}

@freezed
abstract class TimelineRefreshed extends TimelineEvent with _$TimelineRefreshed {
  const TimelineRefreshed._();

  const factory TimelineRefreshed() = _TimelineRefreshed;
}

@freezed
abstract class TimelineLayoutToggled extends TimelineEvent with _$TimelineLayoutToggled {
  const TimelineLayoutToggled._();

  const factory TimelineLayoutToggled() = _TimelineLayoutToggled;
}

@freezed
abstract class TimelineMonthFilterChanged extends TimelineEvent
    with _$TimelineMonthFilterChanged {
  const TimelineMonthFilterChanged._();

  const factory TimelineMonthFilterChanged({
    required String monthKey,
  }) = _TimelineMonthFilterChanged;
}

@freezed
abstract class TimelinePlacementRemoved extends TimelineEvent with _$TimelinePlacementRemoved {
  const TimelinePlacementRemoved._();

  const factory TimelinePlacementRemoved({
    required String placementId,
  }) = _TimelinePlacementRemoved;
}

@freezed
abstract class TimelineMomentAttachedToRoom extends TimelineEvent
    with _$TimelineMomentAttachedToRoom {
  const TimelineMomentAttachedToRoom._();

  const factory TimelineMomentAttachedToRoom({
    required String momentId,
    required String roomId,
  }) = _TimelineMomentAttachedToRoom;
}

@freezed
abstract class TimelineMomentDeleted extends TimelineEvent with _$TimelineMomentDeleted {
  const TimelineMomentDeleted._();

  const factory TimelineMomentDeleted({
    required String momentId,
  }) = _TimelineMomentDeleted;
}

@freezed
abstract class TimelineFeedbackCleared extends TimelineEvent with _$TimelineFeedbackCleared {
  const TimelineFeedbackCleared._();

  const factory TimelineFeedbackCleared() = _TimelineFeedbackCleared;
}
