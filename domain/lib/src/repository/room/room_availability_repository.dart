import '../../../domain.dart';

/// Room Availability Repository.
abstract class RoomAvailabilityRepository {
  /// PUT /api/rooms/{roomId}/availability/options
  Future<Room> updateAvailabilityOptions({
    required String roomId,
    required List<String> startsAt,
    String? title,
  });

  /// POST /api/rooms/{roomId}/availability/slots
  Future<Room> addAvailabilitySlots({
    required String roomId,
    required List<String> startsAt,
  });

  /// PUT /api/rooms/{roomId}/availability
  Future<Room> updateMyAvailability({
    required String roomId,
    required List<String> slotIds,
  });

  /// POST /api/rooms/{roomId}/availability/{slotId}/comments
  Future<Room> addAvailabilityComment({
    required String roomId,
    required String slotId,
    required String content,
  });

  /// POST /api/rooms/{roomId}/availability/{slotId}/select
  Future<Room> selectAvailabilitySlot({
    required String roomId,
    required String slotId,
  });
}
