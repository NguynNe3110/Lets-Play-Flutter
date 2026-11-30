import '../../domain.dart';

abstract class SocialRepository {
  Future<List<Friend>> getFriends();

  Future<FriendRequests> getFriendRequests();

  Future<FriendRequest> sendFriendRequest({required String targetAccountId});

  Future<void> acceptFriendRequest({required String requestId});

  Future<void> rejectFriendRequest({required String requestId});

  Future<List<BlockedUser>> getBlockedUsers();

  Future<void> blockUser({required String userId});

  Future<void> unblockUser({required String userId});

  Future<Conversation> openDirectConversation({required String peerUserId});

  Future<List<Conversation>> getConversations();

  Future<List<ChatMessage>> getConversationMessages({
    required String conversationId,
  });

  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String text,
    String? referencePlacementId,
    String? clientMutationId,
  });

  Future<void> updateReadWatermark({
    required String conversationId,
    required int lastReadSequence,
  });

  Future<void> recallMessage({required String messageId});

  Future<UnreadSummary> getUnreadSummary();
}
