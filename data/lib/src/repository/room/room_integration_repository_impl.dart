import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../source/api/mapper/letplay/api_calendar_link_data_mapper.dart';
import 'room_repository_context.dart';

@LazySingleton(as: RoomIntegrationRepository)
class RoomIntegrationRepositoryImpl implements RoomIntegrationRepository {
  const RoomIntegrationRepositoryImpl(
    this._context,
    this._calendarLinkDataMapper,
  );

  final RoomRepositoryContext _context;
  final ApiCalendarLinkDataMapper _calendarLinkDataMapper;

  @override
  Future<void> registerPushSubscription({
    required String roomId,
    required String endpoint,
    required String p256dh,
    required String auth,
  }) async {
    await _context.service.registerPushSubscription(
      roomId: roomId,
      endpoint: endpoint,
      p256dh: p256dh,
      auth: auth,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<void> markRoomNotificationsRead({
    required String roomId,
  }) async {
    await _context.service.markRoomNotificationsRead(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<CalendarLink?> getCalendarLink({
    required String roomId,
  }) async {
    final data = await _context.service.getCalendarLink(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
    return data == null ? null : _calendarLinkDataMapper.mapToEntity(data);
  }

  @override
  Future<void> saveCalendarLink({
    required String roomId,
    required String eventId,
  }) async {
    await _context.service.saveCalendarLink(
      roomId: roomId,
      eventId: eventId,
      accessToken: await _context.roomToken(roomId),
    );
  }

}
