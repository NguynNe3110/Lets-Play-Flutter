import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'client/room_api_client.dart';
import 'model/letplay/api_moment_data.dart';
import 'model/letplay/api_room_album_data.dart';

@LazySingleton()
class PhotoApiService {
  const PhotoApiService(this._client);

  final RoomApiClient _client;

  Future<ApiRoomAlbumData> getRoomAlbum({
    required String roomId,
    String? accessToken,
  }) {
    return _object<ApiRoomAlbumData>(
      method: 'GET',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/album',
      headers: _headers(accessToken),
      decoder: ApiRoomAlbumData.fromJson,
    );
  }

  Future<List<ApiPhotoPlacementData>> getAlbumPhotos({
    required String albumId,
    required String accessToken,
  }) {
    return _list<ApiPhotoPlacementData>(
      method: 'GET',
      path: '/api/albums/${Uri.encodeComponent(albumId)}/photos',
      headers: _headers(accessToken),
      decoder: ApiPhotoPlacementData.fromJson,
    );
  }

  Future<ApiRoomAlbumData> updateAlbumPolicy({
    required String albumId,
    required String mode,
    required String accessToken,
    int? windowHours,
  }) {
    return _object<ApiRoomAlbumData>(
      method: 'PATCH',
      path: '/api/albums/${Uri.encodeComponent(albumId)}/post-end-policy',
      body: {
        'mode': mode,
        if (windowHours != null) 'windowHours': windowHours,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomAlbumData.fromJson,
    );
  }

  Future<List<ApiPhotoCommentData>> getAlbumComments({
    required String albumId,
    required String accessToken,
  }) {
    return _list<ApiPhotoCommentData>(
      method: 'GET',
      path: '/api/albums/${Uri.encodeComponent(albumId)}/comments',
      headers: _headers(accessToken),
      decoder: ApiPhotoCommentData.fromJson,
    );
  }

  Future<ApiPhotoCommentData> addAlbumComment({
    required String albumId,
    required String text,
    required String clientMutationId,
    required String accessToken,
  }) {
    return _object<ApiPhotoCommentData>(
      method: 'POST',
      path: '/api/albums/${Uri.encodeComponent(albumId)}/comments',
      body: {
        'text': text,
        'clientMutationId': clientMutationId,
      },
      headers: _headers(accessToken),
      decoder: ApiPhotoCommentData.fromJson,
    );
  }

  Future<void> deleteAlbumComment({
    required String commentId,
    required String accessToken,
  }) {
    return _void(
      method: 'DELETE',
      path: '/api/album-comments/${Uri.encodeComponent(commentId)}',
      headers: _headers(accessToken),
    );
  }

  Map<String, String> _headers(String? accessToken) => {
    if (accessToken != null && accessToken.isNotEmpty) 'Authorization': 'Bearer $accessToken',
  };

  Map<String, dynamic> _jsonObject(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }

    return json;
  }

  Future<T> _object<T>({
    required String method,
    required String path,
    required T Function(Map<String, dynamic>) decoder,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final result = await _client.request<T>(
      method: method,
      path: path,
      body: body,
      headers: headers,
      decoder: (json) => decoder(_jsonObject(json)),
    );
    if (result == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }

    return result;
  }

  Future<List<T>> _list<T>({
    required String method,
    required String path,
    required T Function(Map<String, dynamic>) decoder,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final result = await _client.request<List<T>>(
      method: method,
      path: path,
      body: body,
      headers: headers,
      decoder: (json) {
        if (json is! List<dynamic>) {
          throw const FormatException('Expected a JSON array');
        }

        return json.map((item) => decoder(_jsonObject(item))).toList();
      },
    );
    if (result == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }

    return result;
  }

  Future<void> _void({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) {
    return _client.request<void>(
      method: method,
      path: path,
      body: body,
      headers: headers,
    );
  }
}
