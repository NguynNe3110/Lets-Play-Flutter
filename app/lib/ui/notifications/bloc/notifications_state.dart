import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'notifications_state.freezed.dart';

enum NotificationsFilter {
  all('Tất cả'),
  unread('Chưa đọc');

  const NotificationsFilter(this.label);

  final String label;
}

@freezed
abstract class NotificationsState extends BaseBlocState with _$NotificationsState {
  const NotificationsState._();

  const factory NotificationsState({
    @Default(<AggregatedNotification>[]) List<AggregatedNotification> notifications,
    @Default(<FriendRequest>[]) List<FriendRequest> incomingRequests,
    @Default(NotificationsFilter.all) NotificationsFilter filter,
    @Default(true) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default('') String errorMessage,
    @Default('') String toastMessage,
  }) = _NotificationsState;

  List<AggregatedNotification> get filteredNotifications {
    if (filter == NotificationsFilter.unread) {
      return notifications.where((n) => !n.read).toList(growable: false);
    }

    return notifications;
  }

  int get unreadCount => notifications.where((n) => !n.read).length;
}
