import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../client/room_api_client.dart';
import '../../model/letplay/api_social_data.dart';
import 'api_moment_data_mappers.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiFriendDataMapper extends BaseDataMapper<ApiFriendData, Friend> {
  ApiFriendDataMapper(this._client);

  final RoomApiClient _client;

  @override
  Friend mapToEntity(ApiFriendData? data) {
    final resolvedAvatar = _client.resolveMediaUrl(data?.avatarUrl);

    return Friend(
      friendshipId: data?.friendshipId ?? Friend.defaultFriendshipId,
      accountId: data?.accountId ?? Friend.defaultAccountId,
      email: data?.email ?? Friend.defaultEmail,
      displayName: data?.displayName ?? Friend.defaultDisplayName,
      avatarUrl: resolvedAvatar.isEmpty ? null : resolvedAvatar,
      friendsSince: parseRoomInstant(data?.friendsSince),
    );
  }
}

@Injectable()
class ApiFriendRequestDataMapper extends BaseDataMapper<ApiFriendRequestData, FriendRequest> {
  @override
  FriendRequest mapToEntity(ApiFriendRequestData? data) {
    return FriendRequest(
      id: data?.id ?? FriendRequest.defaultId,
      senderAccountId: data?.senderAccountId ?? FriendRequest.defaultSenderAccountId,
      senderDisplayName: data?.senderDisplayName ?? FriendRequest.defaultSenderDisplayName,
      receiverAccountId: data?.receiverAccountId ?? FriendRequest.defaultReceiverAccountId,
      receiverDisplayName: data?.receiverDisplayName ?? FriendRequest.defaultReceiverDisplayName,
      status: data?.status ?? FriendRequest.defaultStatus,
      createdAt: parseRoomInstant(data?.createdAt),
    );
  }
}

@Injectable()
class ApiFriendRequestsDataMapper extends BaseDataMapper<ApiFriendRequestsData, FriendRequests> {
  ApiFriendRequestsDataMapper(this._requestMapper);

  final ApiFriendRequestDataMapper _requestMapper;

  @override
  FriendRequests mapToEntity(ApiFriendRequestsData? data) {
    return FriendRequests(
      incoming: _requestMapper.mapToListEntity(data?.incoming),
      outgoing: _requestMapper.mapToListEntity(data?.outgoing),
    );
  }
}

@Injectable()
class ApiBlockedUserDataMapper extends BaseDataMapper<ApiBlockedUserData, BlockedUser> {
  @override
  BlockedUser mapToEntity(ApiBlockedUserData? data) {
    return BlockedUser(
      blockId: data?.blockId ?? BlockedUser.defaultBlockId,
      blockedAccountId: data?.blockedAccountId ?? BlockedUser.defaultBlockedAccountId,
      blockedDisplayName: data?.blockedDisplayName ?? BlockedUser.defaultBlockedDisplayName,
      createdAt: parseRoomInstant(data?.createdAt),
    );
  }
}

@Injectable()
class ApiConversationDataMapper extends BaseDataMapper<ApiConversationData, Conversation> {
  ApiConversationDataMapper(this._userMapper);

  final ApiSocialUserDataMapper _userMapper;

  @override
  Conversation mapToEntity(ApiConversationData? data) {
    return Conversation(
      id: data?.id ?? Conversation.defaultId,
      peer: _userMapper.mapToEntity(data?.peer),
      lastMessage: data?.lastMessage,
      lastMessageAt: parseRoomInstant(data?.lastMessageAt),
      unreadCount: data?.unreadCount ?? Conversation.defaultUnreadCount,
      updatedAt: parseRoomInstant(data?.updatedAt),
    );
  }
}

@Injectable()
class ApiChatMessageDataMapper extends BaseDataMapper<ApiChatMessageData, ChatMessage> {
  @override
  ChatMessage mapToEntity(ApiChatMessageData? data) {
    return ChatMessage(
      id: data?.id ?? ChatMessage.defaultId,
      conversationId: data?.conversationId ?? ChatMessage.defaultConversationId,
      senderId: data?.senderId ?? ChatMessage.defaultSenderId,
      senderDisplayName: data?.senderDisplayName ?? ChatMessage.defaultSenderDisplayName,
      text: data?.text ?? ChatMessage.defaultText,
      referencePlacementId: data?.referencePlacementId,
      sequence: data?.sequence ?? ChatMessage.defaultSequence,
      state: MessageState.values.firstWhere(
        (value) => value.serverValue == data?.state,
        orElse: () => ChatMessage.defaultState,
      ),
      createdAt: parseRoomInstant(data?.createdAt),
    );
  }
}

@Injectable()
class ApiUnreadSummaryDataMapper extends BaseDataMapper<ApiUnreadSummaryData, UnreadSummary> {
  @override
  UnreadSummary mapToEntity(ApiUnreadSummaryData? data) {
    return UnreadSummary(
      conversationUnreadTotal:
          data?.conversationUnreadTotal ?? UnreadSummary.defaultConversationUnreadTotal,
      notificationUnreadTotal:
          data?.notificationUnreadTotal ?? UnreadSummary.defaultNotificationUnreadTotal,
    );
  }
}
