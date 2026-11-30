import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import 'room_repository_context.dart';
import 'source/api/mapper/letplay/api_social_data_mappers.dart';
import 'source/api/social_media_api_service.dart';

@LazySingleton(as: SocialRepository)
class SocialRepositoryImpl implements SocialRepository {
  const SocialRepositoryImpl(
    this._context,
    this._service,
    this._friendMapper,
    this._friendRequestMapper,
    this._friendRequestsMapper,
    this._blockedUserMapper,
    this._conversationMapper,
    this._chatMessageMapper,
    this._unreadSummaryMapper,
  );

  final RoomRepositoryContext _context;
  final SocialMediaApiService _service;
  final ApiFriendDataMapper _friendMapper;
  final ApiFriendRequestDataMapper _friendRequestMapper;
  final ApiFriendRequestsDataMapper _friendRequestsMapper;
  final ApiBlockedUserDataMapper _blockedUserMapper;
  final ApiConversationDataMapper _conversationMapper;
  final ApiChatMessageDataMapper _chatMessageMapper;
  final ApiUnreadSummaryDataMapper _unreadSummaryMapper;

  @override
  Future<List<Friend>> getFriends() async {
    final token = await _context.unifiedToken();
    final data = await _service.getFriends(accessToken: token);

    return _friendMapper.mapToListEntity(data);
  }

  @override
  Future<FriendRequests> getFriendRequests() async {
    final token = await _context.unifiedToken();
    final data = await _service.getFriendRequests(accessToken: token);

    return _friendRequestsMapper.mapToEntity(data);
  }

  @override
  Future<FriendRequest> sendFriendRequest({required String targetAccountId}) async {
    final token = await _context.unifiedToken();
    final data = await _service.sendFriendRequest(
      accessToken: token,
      targetAccountId: targetAccountId,
    );

    return _friendRequestMapper.mapToEntity(data);
  }

  @override
  Future<void> acceptFriendRequest({required String requestId}) async {
    final token = await _context.unifiedToken();
    await _service.acceptFriendRequest(accessToken: token, requestId: requestId);
  }

  @override
  Future<void> rejectFriendRequest({required String requestId}) async {
    final token = await _context.unifiedToken();
    await _service.rejectFriendRequest(accessToken: token, requestId: requestId);
  }

  @override
  Future<List<BlockedUser>> getBlockedUsers() async {
    final token = await _context.unifiedToken();
    final data = await _service.getBlockedUsers(accessToken: token);

    return _blockedUserMapper.mapToListEntity(data);
  }

  @override
  Future<void> blockUser({required String userId}) async {
    final token = await _context.unifiedToken();
    await _service.blockUser(accessToken: token, userId: userId);
  }

  @override
  Future<void> unblockUser({required String userId}) async {
    final token = await _context.unifiedToken();
    await _service.unblockUser(accessToken: token, userId: userId);
  }

  @override
  Future<Conversation> openDirectConversation({required String peerUserId}) async {
    final token = await _context.unifiedToken();
    final data = await _service.openDirectConversation(
      accessToken: token,
      peerUserId: peerUserId,
    );

    return _conversationMapper.mapToEntity(data);
  }

  @override
  Future<List<Conversation>> getConversations() async {
    final token = await _context.unifiedToken();
    final data = await _service.getConversations(accessToken: token);

    return _conversationMapper.mapToListEntity(data);
  }

  @override
  Future<List<ChatMessage>> getConversationMessages({
    required String conversationId,
  }) async {
    final token = await _context.unifiedToken();
    final data = await _service.getConversationMessages(
      accessToken: token,
      conversationId: conversationId,
    );

    return _chatMessageMapper.mapToListEntity(data);
  }

  @override
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String text,
    String? referencePlacementId,
    String? clientMutationId,
  }) async {
    final token = await _context.unifiedToken();
    final data = await _service.sendMessage(
      accessToken: token,
      conversationId: conversationId,
      text: text,
      referencePlacementId: referencePlacementId,
      clientMutationId: clientMutationId,
    );

    return _chatMessageMapper.mapToEntity(data);
  }

  @override
  Future<void> updateReadWatermark({
    required String conversationId,
    required int lastReadSequence,
  }) async {
    final token = await _context.unifiedToken();
    await _service.updateReadWatermark(
      accessToken: token,
      conversationId: conversationId,
      lastReadSequence: lastReadSequence,
    );
  }

  @override
  Future<void> recallMessage({required String messageId}) async {
    final token = await _context.unifiedToken();
    await _service.recallMessage(accessToken: token, messageId: messageId);
  }

  @override
  Future<UnreadSummary> getUnreadSummary() async {
    final token = await _context.unifiedToken();
    final data = await _service.getUnreadSummary(accessToken: token);

    return _unreadSummaryMapper.mapToEntity(data);
  }
}
