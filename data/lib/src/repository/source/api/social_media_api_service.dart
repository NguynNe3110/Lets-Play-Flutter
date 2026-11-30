import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'client/room_api_client.dart';
import 'model/letplay/api_moment_data.dart';
import 'model/letplay/api_social_data.dart';

@LazySingleton()
class SocialMediaApiService {
  const SocialMediaApiService(this._client);

  final RoomApiClient _client;

  Future<ApiAccountData> getCurrentAccount({
    required String accessToken,
  }) {
    return _object<ApiAccountData>(
      method: 'GET',
      path: '/api/auth/me',
      headers: _headers(accessToken),
      decoder: ApiAccountData.fromJson,
    );
  }

  Future<ApiMediaAssetData> uploadMedia({
    required String accessToken,
    required List<int> bytes,
    required String fileName,
    String? contentType,
  }) async {
    final resolvedMediaType = _parseMediaType(contentType);
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: resolvedMediaType,
      ),
    });

    final result = await _client.uploadMultipart<ApiMediaAssetData>(
      path: '/api/media/upload',
      formData: formData,
      headers: _headers(accessToken),
      decoder: (json) => ApiMediaAssetData.fromJson(_jsonObject(json)),
    );
    if (result == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }

    return result;
  }

  Future<ApiMomentReceiptData> publishMoment({
    required String accessToken,
    required String clientMutationId,
    required String mediaAssetId,
    String? caption,
    Map<String, dynamic>? personalDestination,
    String? roomId,
  }) {
    return _object<ApiMomentReceiptData>(
      method: 'POST',
      path: '/api/moments',
      body: {
        'clientMutationId': clientMutationId,
        'mediaAssetId': mediaAssetId,
        if (caption != null && caption.trim().isNotEmpty) 'caption': caption.trim(),
        'destinations': {
          if (personalDestination != null) 'personal': personalDestination,
          if (roomId != null && roomId.isNotEmpty) 'room': {'roomId': roomId},
        },
      },
      headers: _headers(accessToken),
      decoder: ApiMomentReceiptData.fromJson,
    );
  }

  Future<ApiMomentReceiptData> addMomentPlacements({
    required String accessToken,
    required String momentId,
    required String clientMutationId,
    Map<String, dynamic>? personalDestination,
    String? roomId,
  }) {
    return _object<ApiMomentReceiptData>(
      method: 'POST',
      path: '/api/moments/${Uri.encodeComponent(momentId)}/placements',
      body: {
        'clientMutationId': clientMutationId,
        'destinations': {
          if (personalDestination != null) 'personal': personalDestination,
          if (roomId != null && roomId.isNotEmpty) 'room': {'roomId': roomId},
        },
      },
      headers: _headers(accessToken),
      decoder: ApiMomentReceiptData.fromJson,
    );
  }

  Future<List<ApiMomentData>> getMyMoments({
    required String accessToken,
  }) {
    return _list<ApiMomentData>(
      method: 'GET',
      path: '/api/me/moments',
      headers: _headers(accessToken),
      decoder: ApiMomentData.fromJson,
    );
  }

  Future<void> deleteMoment({
    required String accessToken,
    required String momentId,
  }) {
    return _void(
      method: 'DELETE',
      path: '/api/moments/${Uri.encodeComponent(momentId)}',
      headers: _headers(accessToken),
    );
  }

  Future<List<ApiPhotoPlacementData>> getPhotoFeed({
    required String accessToken,
  }) {
    return _list<ApiPhotoPlacementData>(
      method: 'GET',
      path: '/api/photo-feed',
      headers: _headers(accessToken),
      decoder: ApiPhotoPlacementData.fromJson,
    );
  }

  Future<void> setPhotoReaction({
    required String accessToken,
    required String placementId,
    required String reactionType,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/placements/${Uri.encodeComponent(placementId)}/my-reaction',
      body: {'type': reactionType},
      headers: _headers(accessToken),
    );
  }

  Future<void> removePhotoReaction({
    required String accessToken,
    required String placementId,
  }) {
    return _void(
      method: 'DELETE',
      path: '/api/placements/${Uri.encodeComponent(placementId)}/my-reaction',
      headers: _headers(accessToken),
    );
  }

  Future<void> removePlacement({
    required String accessToken,
    required String placementId,
    String? reason,
  }) {
    final query = reason != null && reason.trim().isNotEmpty
        ? '?reason=${Uri.encodeQueryComponent(reason.trim())}'
        : '';

    return _void(
      method: 'DELETE',
      path: '/api/placements/${Uri.encodeComponent(placementId)}$query',
      headers: _headers(accessToken),
    );
  }

  Future<List<ApiPhotoCommentData>> getPlacementComments({
    required String accessToken,
    required String placementId,
  }) {
    return _list<ApiPhotoCommentData>(
      method: 'GET',
      path: '/api/placements/${Uri.encodeComponent(placementId)}/comments',
      headers: _headers(accessToken),
      decoder: ApiPhotoCommentData.fromJson,
    );
  }

  Future<ApiPhotoCommentData> addPlacementComment({
    required String accessToken,
    required String placementId,
    required String text,
    required String clientMutationId,
  }) {
    return _object<ApiPhotoCommentData>(
      method: 'POST',
      path: '/api/placements/${Uri.encodeComponent(placementId)}/comments',
      body: {
        'text': text,
        'clientMutationId': clientMutationId,
      },
      headers: _headers(accessToken),
      decoder: ApiPhotoCommentData.fromJson,
    );
  }

  Future<void> deletePhotoComment({
    required String accessToken,
    required String commentId,
  }) {
    return _void(
      method: 'DELETE',
      path: '/api/photo-comments/${Uri.encodeComponent(commentId)}',
      headers: _headers(accessToken),
    );
  }

  Future<List<ApiFriendData>> getFriends({
    required String accessToken,
  }) {
    return _list<ApiFriendData>(
      method: 'GET',
      path: '/api/friends',
      headers: _headers(accessToken),
      decoder: ApiFriendData.fromJson,
    );
  }

  Future<ApiFriendRequestsData> getFriendRequests({
    required String accessToken,
  }) {
    return _object<ApiFriendRequestsData>(
      method: 'GET',
      path: '/api/friends/requests',
      headers: _headers(accessToken),
      decoder: ApiFriendRequestsData.fromJson,
    );
  }

  Future<ApiFriendRequestData> sendFriendRequest({
    required String accessToken,
    required String targetAccountId,
  }) {
    return _object<ApiFriendRequestData>(
      method: 'POST',
      path: '/api/friends/requests',
      body: {'targetAccountId': targetAccountId},
      headers: _headers(accessToken),
      decoder: ApiFriendRequestData.fromJson,
    );
  }

  Future<void> acceptFriendRequest({
    required String accessToken,
    required String requestId,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/friends/requests/${Uri.encodeComponent(requestId)}/accept',
      headers: _headers(accessToken),
    );
  }

  Future<void> rejectFriendRequest({
    required String accessToken,
    required String requestId,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/friends/requests/${Uri.encodeComponent(requestId)}/reject',
      headers: _headers(accessToken),
    );
  }

  Future<List<ApiBlockedUserData>> getBlockedUsers({
    required String accessToken,
  }) {
    return _list<ApiBlockedUserData>(
      method: 'GET',
      path: '/api/users/blocked',
      headers: _headers(accessToken),
      decoder: ApiBlockedUserData.fromJson,
    );
  }

  Future<void> blockUser({
    required String accessToken,
    required String userId,
  }) {
    return _void(
      method: 'POST',
      path: '/api/users/${Uri.encodeComponent(userId)}/block',
      headers: _headers(accessToken),
    );
  }

  Future<void> unblockUser({
    required String accessToken,
    required String userId,
  }) {
    return _void(
      method: 'DELETE',
      path: '/api/users/${Uri.encodeComponent(userId)}/block',
      headers: _headers(accessToken),
    );
  }

  Future<ApiConversationData> openDirectConversation({
    required String accessToken,
    required String peerUserId,
  }) {
    return _object<ApiConversationData>(
      method: 'POST',
      path: '/api/conversations/direct',
      body: {'peerUserId': peerUserId},
      headers: _headers(accessToken),
      decoder: ApiConversationData.fromJson,
    );
  }

  Future<List<ApiConversationData>> getConversations({
    required String accessToken,
  }) {
    return _list<ApiConversationData>(
      method: 'GET',
      path: '/api/conversations',
      headers: _headers(accessToken),
      decoder: ApiConversationData.fromJson,
    );
  }

  Future<List<ApiChatMessageData>> getConversationMessages({
    required String accessToken,
    required String conversationId,
  }) {
    return _list<ApiChatMessageData>(
      method: 'GET',
      path: '/api/conversations/${Uri.encodeComponent(conversationId)}/messages',
      headers: _headers(accessToken),
      decoder: ApiChatMessageData.fromJson,
    );
  }

  Future<ApiChatMessageData> sendMessage({
    required String accessToken,
    required String conversationId,
    required String text,
    String? referencePlacementId,
    String? clientMutationId,
  }) {
    return _object<ApiChatMessageData>(
      method: 'POST',
      path: '/api/conversations/${Uri.encodeComponent(conversationId)}/messages',
      body: {
        'text': text,
        if (referencePlacementId != null && referencePlacementId.isNotEmpty)
          'referencePlacementId': referencePlacementId,
        if (clientMutationId != null && clientMutationId.isNotEmpty)
          'clientMutationId': clientMutationId,
      },
      headers: _headers(accessToken),
      decoder: ApiChatMessageData.fromJson,
    );
  }

  Future<void> updateReadWatermark({
    required String accessToken,
    required String conversationId,
    required int lastReadSequence,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/conversations/${Uri.encodeComponent(conversationId)}/read-watermark',
      body: {'lastReadSequence': lastReadSequence},
      headers: _headers(accessToken),
    );
  }

  Future<void> recallMessage({
    required String accessToken,
    required String messageId,
  }) {
    return _void(
      method: 'POST',
      path: '/api/messages/${Uri.encodeComponent(messageId)}/recall',
      headers: _headers(accessToken),
    );
  }

  Future<ApiUnreadSummaryData> getUnreadSummary({
    required String accessToken,
  }) {
    return _object<ApiUnreadSummaryData>(
      method: 'GET',
      path: '/api/me/unread-summary',
      headers: _headers(accessToken),
      decoder: ApiUnreadSummaryData.fromJson,
    );
  }

  DioMediaType _parseMediaType(String? contentType) {
    final value = (contentType ?? 'image/jpeg').trim();
    final parts = value.split('/');
    if (parts.length == 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return DioMediaType(parts[0], parts[1]);
    }

    return DioMediaType('image', 'jpeg');
  }

  Map<String, String> _headers(String accessToken) => {
        'Authorization': 'Bearer $accessToken',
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
  }) =>
      _client.request<void>(
        method: method,
        path: path,
        body: body,
        headers: headers,
      );
}
