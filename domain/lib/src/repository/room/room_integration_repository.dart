import '../../../domain.dart';

/// Room Integration Repository.
abstract class RoomIntegrationRepository {
  /// POST /api/rooms/{roomId}/push-subscriptions
  Future<void> registerPushSubscription({
    required String roomId,
    required String endpoint,
    required String p256dh,
    required String auth,
  });

  /// POST /api/rooms/{roomId}/notifications/read
  Future<void> markRoomNotificationsRead({
    required String roomId,
  });

  /// GET /api/rooms/{roomId}/calendar-link
  Future<CalendarLink?> getCalendarLink({
    required String roomId,
  });

  /// PUT /api/rooms/{roomId}/calendar-link
  Future<void> saveCalendarLink({
    required String roomId,
    required String eventId,
  });
}
