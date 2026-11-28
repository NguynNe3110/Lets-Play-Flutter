import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../source/api/mapper/letplay/api_account_room_data_mapper.dart';
import '../source/api/mapper/letplay/api_my_room_data_mapper.dart';
import '../source/api/mapper/letplay/api_room_event_data_mapper.dart';
import '../source/api/mapper/letplay/api_room_preview_data_mapper.dart';
import 'room_repository_context.dart';

@LazySingleton(as: RoomMembershipRepository)
class RoomMembershipRepositoryImpl implements RoomMembershipRepository {
  const RoomMembershipRepositoryImpl(
    this._context,
    this._accountRoomDataMapper,
    this._roomPreviewDataMapper,
    this._myRoomDataMapper,
    this._eventMapper,
  );

  final RoomRepositoryContext _context;
  final ApiAccountRoomDataMapper _accountRoomDataMapper;
  final ApiRoomPreviewDataMapper _roomPreviewDataMapper;
  final ApiMyRoomDataMapper _myRoomDataMapper;
  final ApiRoomEventDataMapper _eventMapper;

  @override
  Future<Room> createRoom({
    required String requestId,
    required String guestId,
    required String displayName,
    required String roomName,
    String? eventDate,
    String? eventTime,
    String? region,
  }) async {
    final accountToken = await _context.optionalAccountToken();
    final data = await _context.service.createRoom(
      requestId: requestId,
      guestId: guestId,
      displayName: displayName,
      roomName: roomName,
      eventDate: eventDate,
      eventTime: eventTime,
      region: region,
      accessToken: accountToken,
    );
    await _context.saveIssuedToken(data, requireGuestToken: accountToken == null);
    return _context.mapRoom(data);
  }

  @override
  Future<List<AccountRoom>> getAccountRooms() async {
    final data = await _context.service.getAccountRooms(
      accessToken: await _context.accountToken(),
    );
    return _accountRoomDataMapper.mapToListEntity(data);
  }

  @override
  Future<RoomPreview> previewRoom({
    required String inviteCode,
  }) async {
    final data = await _context.service.previewRoom(
      inviteCode: inviteCode,
    );
    _context.requireId(data.id);
    return _roomPreviewDataMapper.mapToEntity(data);
  }

  @override
  Future<Room> joinRoom({
    required String guestId,
    required String displayName,
    required String inviteCode,
  }) async {
    final accountToken = await _context.optionalAccountToken();
    final data = await _context.service.joinRoom(
      guestId: guestId,
      displayName: displayName,
      inviteCode: inviteCode,
      accessToken: accountToken,
    );
    await _context.saveIssuedToken(data, requireGuestToken: accountToken == null);
    return _context.mapRoom(data);
  }

  @override
  Future<List<MyRoom>> getMyRooms() async {
    final accountToken = await _context.optionalAccountToken();
    final guestTokens = (await _context.tokens.readAll()).values.toSet().toList();
    if (accountToken == null && guestTokens.isEmpty) {
      return const [];
    }
    final data = await _context.service.getMyRooms(
      accessToken: accountToken,
      guestTokens: guestTokens,
    );
    return _myRoomDataMapper.mapToListEntity(data);
  }

  @override
  Future<Room> getRoom({
    required String roomId,
  }) async {
    final data = await _context.service.getRoom(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<void> claimRoom({
    required String roomId,
  }) async {
    final accountToken = await _context.accountToken();
    final guestToken = await _context.tokens.read(roomId);
    if (guestToken == null || guestToken.isEmpty) {
      throw const RemoteException(
        kind: RemoteExceptionKind.serverUndefined, httpErrorCode: 401,
      );
    }
    await _context.service.claimRoom(
      roomId: roomId, accessToken: accountToken, guestToken: guestToken,
    );
  }

  @override
  Future<void> leaveRoom({
    required String roomId,
  }) async {
    await _context.service.leaveRoom(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<void> removeRoomMember({
    required String roomId,
    required String membershipId,
  }) async {
    await _context.service.removeRoomMember(
      roomId: roomId,
      membershipId: membershipId,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<Room> endRoom({
    required String roomId,
  }) async {
    final data = await _context.service.endRoom(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> reopenRoom({
    required String roomId,
  }) async {
    final data = await _context.service.reopenRoom(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Stream<RoomEvent> watchRoomEvents({
    required String roomId,
    int? lastKnownRevision,
  }) async* {
    final token = await _context.roomToken(roomId);
    yield* _context.service.watchRoomEvents(
      roomId: roomId,
      accessToken: token,
      lastKnownRevision: lastKnownRevision,
    ).map(_eventMapper.mapToEntity);
  }

}
