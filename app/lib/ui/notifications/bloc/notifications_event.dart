import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';
import 'notifications_state.dart';

part 'notifications_event.freezed.dart';

abstract class NotificationsEvent extends BaseBlocEvent {
  const NotificationsEvent();
}

@freezed
abstract class NotificationsInitiated extends NotificationsEvent with _$NotificationsInitiated {
  const NotificationsInitiated._();

  const factory NotificationsInitiated() = _NotificationsInitiated;
}

@freezed
abstract class NotificationsRefreshed extends NotificationsEvent with _$NotificationsRefreshed {
  const NotificationsRefreshed._();

  const factory NotificationsRefreshed() = _NotificationsRefreshed;
}

@freezed
abstract class NotificationsFilterChanged extends NotificationsEvent
    with _$NotificationsFilterChanged {
  const NotificationsFilterChanged._();

  const factory NotificationsFilterChanged({
    required NotificationsFilter filter,
  }) = _NotificationsFilterChanged;
}

@freezed
abstract class NotificationsAllMarkedRead extends NotificationsEvent
    with _$NotificationsAllMarkedRead {
  const NotificationsAllMarkedRead._();

  const factory NotificationsAllMarkedRead() = _NotificationsAllMarkedRead;
}

@freezed
abstract class NotificationRoomMarkedRead extends NotificationsEvent
    with _$NotificationRoomMarkedRead {
  const NotificationRoomMarkedRead._();

  const factory NotificationRoomMarkedRead({
    required String roomId,
  }) = _NotificationRoomMarkedRead;
}

@freezed
abstract class NotificationFriendRequestResponded extends NotificationsEvent
    with _$NotificationFriendRequestResponded {
  const NotificationFriendRequestResponded._();

  const factory NotificationFriendRequestResponded({
    required String requestId,
    required bool accept,
  }) = _NotificationFriendRequestResponded;
}

@freezed
abstract class NotificationsFeedbackCleared extends NotificationsEvent
    with _$NotificationsFeedbackCleared {
  const NotificationsFeedbackCleared._();

  const factory NotificationsFeedbackCleared() = _NotificationsFeedbackCleared;
}
