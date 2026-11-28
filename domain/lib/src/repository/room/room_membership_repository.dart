import '../../../domain.dart';

/// Room Membership Repository.
abstract class RoomMembershipRepository {
  /// POST /api/rooms
  Future<Room> createRoom({
    required String requestId,
    required String guestId,
    required String displayName,
    required String roomName,
    String? eventDate,
    String? eventTime,
    String? region,
  });

  /// GET /api/auth/rooms
  Future<List<AccountRoom>> getAccountRooms();

  /// POST /api/rooms/preview
  Future<RoomPreview> previewRoom({
    required String inviteCode,
  });

  /// POST /api/rooms/join
  Future<Room> joinRoom({
    required String guestId,
    required String displayName,
    required String inviteCode,
  });

  /// GET /api/rooms/mine
  Future<List<MyRoom>> getMyRooms();

  /// GET /api/rooms/{roomId}
  Future<Room> getRoom({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/claim
  Future<void> claimRoom({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/leave
  Future<void> leaveRoom({
    required String roomId,
  });

  /// DELETE /api/rooms/{roomId}/members/{membershipId}
  Future<void> removeRoomMember({
    required String roomId,
    required String membershipId,
  });

  /// POST /api/rooms/{roomId}/end
  Future<Room> endRoom({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/reopen
  Future<Room> reopenRoom({
    required String roomId,
  });

  /// GET /api/rooms/{roomId}/events
  Stream<RoomEvent> watchRoomEvents({
    required String roomId,
    int? lastKnownRevision,
  });
}
