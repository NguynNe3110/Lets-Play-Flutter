import '../../../domain.dart';

/// Room Collaboration Repository.
abstract class RoomCollaborationRepository {
  /// PUT /api/rooms/{roomId}/plan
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
  });

  /// PUT /api/rooms/{roomId}/attendance
  Future<Room> updateAttendance({
    required String roomId,
    required AttendanceStatus status,
  });

  /// PUT /api/rooms/{roomId}/meetup-point
  Future<void> updateMeetupPoint({
    required String roomId,
    required double latitude,
    required double longitude,
  });

  /// PUT /api/rooms/{roomId}/preferences
  Future<void> updatePreferences({
    required String roomId,
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  });

  /// PUT /api/rooms/{roomId}/ride
  Future<void> updateRide({
    required String roomId,
    required bool hasVehicle,
    required int seatsAvailable,
    String? pickupArea,
    String? note,
  });

  /// GET /api/rooms/{roomId}/collaboration
  Future<RoomCollaboration> getRoomCollaboration({
    required String roomId,
  });
}
