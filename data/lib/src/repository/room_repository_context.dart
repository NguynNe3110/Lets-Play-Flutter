import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'source/api/mapper/letplay/api_room_data_mapper.dart';
import 'source/api/model/letplay/api_room_data.dart';
import 'source/api/room_api_service.dart';
import 'source/preference/app_preferences.dart';
import 'source/preference/room_token_store.dart';

/// Existing credential and room-response helpers shared by the feature repos.
@LazySingleton()
class RoomRepositoryContext {
  const RoomRepositoryContext(this.service, this.preferences, this.tokens, this.roomMapper);

  final RoomApiService service;
  final AppPreferences preferences;
  final RoomTokenStore tokens;
  final ApiRoomDataMapper roomMapper;

  Future<String?> optionalAccountToken() async {
    final token = await preferences.accessToken;
    return token.isEmpty ? null : token;
  }

  Future<String> accountToken() async {
    final token = await optionalAccountToken();
    if (token == null) {
      throw const RemoteException(
        kind: RemoteExceptionKind.serverUndefined, httpErrorCode: 401,
      );
    }
    return token;
  }

  Future<String> roomToken(String roomId) async {
    final guest = await tokens.read(roomId);
    if (guest != null && guest.isNotEmpty) {
      return guest;
    }
    return accountToken();
  }

  /// Resolves Unified Identity token (Account Session Token or Guest Room Token).
  Future<String?> optionalUnifiedToken({String? preferredRoomId}) async {
    if (preferredRoomId != null && preferredRoomId.isNotEmpty) {
      final preferredGuest = await tokens.read(preferredRoomId);
      if (preferredGuest != null && preferredGuest.isNotEmpty) {
        return preferredGuest;
      }
    }
    final account = await optionalAccountToken();
    if (account != null) {
      return account;
    }
    final allGuestTokens = await tokens.readAll();
    for (final token in allGuestTokens.values) {
      if (token.isNotEmpty) {
        return token;
      }
    }
    return null;
  }

  Future<String> unifiedToken({String? preferredRoomId}) async {
    final token = await optionalUnifiedToken(preferredRoomId: preferredRoomId);
    if (token == null) {
      throw const RemoteException(
        kind: RemoteExceptionKind.serverUndefined,
        httpErrorCode: 401,
      );
    }
    return token;
  }

  void requireId(String? id) {
    if (id == null || id.trim().isEmpty) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
  }

  Future<void> saveIssuedToken(
    ApiRoomData data, {
    required bool requireGuestToken,
  }) async {
    requireId(data.id);
    final token = data.accessToken;
    if (token != null && token.isNotEmpty) {
      await tokens.save(data.id!, token);
    } else if (requireGuestToken) {
      final savedToken = await tokens.read(data.id!);
      if (savedToken == null || savedToken.isEmpty) {
        throw const RemoteException(kind: RemoteExceptionKind.decodeError);
      }
    }
  }

  Room mapRoom(ApiRoomData data, {String? expectedRoomId}) {
    requireId(data.id);
    if (expectedRoomId != null && data.id != expectedRoomId) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
    // BaseFutureUseCase logs outputs. Credentials must remain in secure storage.
    return roomMapper.mapToEntity(data).copyWith(
      accessToken: Room.defaultAccessToken,
    );
  }

}
