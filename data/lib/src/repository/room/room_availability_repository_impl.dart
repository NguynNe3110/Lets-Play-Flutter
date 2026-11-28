import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import 'room_repository_context.dart';

@LazySingleton(as: RoomAvailabilityRepository)
class RoomAvailabilityRepositoryImpl implements RoomAvailabilityRepository {
  const RoomAvailabilityRepositoryImpl(
    this._context,
  );

  final RoomRepositoryContext _context;

  @override
  Future<Room> updateAvailabilityOptions({
    required String roomId,
    required List<String> startsAt,
    String? title,
  }) async {
    final data = await _context.service.updateAvailabilityOptions(
      roomId: roomId,
      startsAt: startsAt,
      title: title,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> addAvailabilitySlots({
    required String roomId,
    required List<String> startsAt,
  }) async {
    final data = await _context.service.addAvailabilitySlots(
      roomId: roomId,
      startsAt: startsAt,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateMyAvailability({
    required String roomId,
    required List<String> slotIds,
  }) async {
    final data = await _context.service.updateMyAvailability(
      roomId: roomId,
      slotIds: slotIds,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> addAvailabilityComment({
    required String roomId,
    required String slotId,
    required String content,
  }) async {
    final data = await _context.service.addAvailabilityComment(
      roomId: roomId,
      slotId: slotId,
      content: content,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> selectAvailabilitySlot({
    required String roomId,
    required String slotId,
  }) async {
    final data = await _context.service.selectAvailabilitySlot(
      roomId: roomId,
      slotId: slotId,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

}
