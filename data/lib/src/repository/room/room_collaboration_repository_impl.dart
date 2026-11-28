import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../source/api/mapper/letplay/api_room_collaboration_data_mapper.dart';
import 'room_repository_context.dart';

@LazySingleton(as: RoomCollaborationRepository)
class RoomCollaborationRepositoryImpl implements RoomCollaborationRepository {
  const RoomCollaborationRepositoryImpl(
    this._context,
    this._roomCollaborationDataMapper,
  );

  final RoomRepositoryContext _context;
  final ApiRoomCollaborationDataMapper _roomCollaborationDataMapper;

  @override
  Future<Room> updateRoomPlan({
    required String roomId,
    String? name,
    String? eventDate,
    String? eventTime,
    String? region,
    String? notes,
    double? latitude,
    double? longitude,
    String? weatherFallback,
    bool? cancelled,
  }) async {
    final data = await _context.service.updateRoomPlan(
      roomId: roomId,
      name: name,
      eventDate: eventDate,
      eventTime: eventTime,
      region: region,
      notes: notes,
      latitude: latitude,
      longitude: longitude,
      weatherFallback: weatherFallback,
      cancelled: cancelled,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateAttendance({
    required String roomId,
    required AttendanceStatus status,
  }) async {
    if (status == AttendanceStatus.unknown || status == AttendanceStatus.noResponse) {
      throw ArgumentError.value(status, 'status', 'Cannot submit response-only status');
    }
    final data = await _context.service.updateAttendance(
      roomId: roomId,
      status: status.serverValue,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<void> updateMeetupPoint({
    required String roomId,
    required double latitude,
    required double longitude,
  }) async {
    await _context.service.updateMeetupPoint(
      roomId: roomId,
      latitude: latitude,
      longitude: longitude,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<void> updatePreferences({
    required String roomId,
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  }) async {
    await _context.service.updatePreferences(
      roomId: roomId,
      preferences: preferences,
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<void> updateRide({
    required String roomId,
    required bool hasVehicle,
    required int seatsAvailable,
    String? pickupArea,
    String? note,
  }) async {
    await _context.service.updateRide(
      roomId: roomId,
      hasVehicle: hasVehicle,
      seatsAvailable: seatsAvailable,
      pickupArea: pickupArea,
      note: note,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<RoomCollaboration> getRoomCollaboration({
    required String roomId,
  }) async {
    final data = await _context.service.getRoomCollaboration(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
    return _roomCollaborationDataMapper.mapToEntity(data);
  }

}
