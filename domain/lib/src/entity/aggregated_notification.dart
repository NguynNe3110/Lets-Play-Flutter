import 'package:freezed_annotation/freezed_annotation.dart';

part 'aggregated_notification.freezed.dart';

@freezed
abstract class AggregatedNotification with _$AggregatedNotification {
  const factory AggregatedNotification({
    @Default(AggregatedNotification.defaultId) String id,
    @Default(AggregatedNotification.defaultRoomId) String roomId,
    @Default(AggregatedNotification.defaultRoomName) String roomName,
    @Default(AggregatedNotification.defaultType) String type,
    @Default(AggregatedNotification.defaultTitle) String title,
    @Default(AggregatedNotification.defaultBody) String body,
    @Default(AggregatedNotification.defaultCreatedAt) DateTime? createdAt,
    @Default(AggregatedNotification.defaultRead) bool read,
  }) = _AggregatedNotification;

  static const defaultId = '';
  static const defaultRoomId = '';
  static const defaultRoomName = '';
  static const defaultType = '';
  static const defaultTitle = '';
  static const defaultBody = '';
  static const DateTime? defaultCreatedAt = null;
  static const defaultRead = false;
}
