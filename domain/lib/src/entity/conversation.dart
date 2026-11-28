import 'package:freezed_annotation/freezed_annotation.dart';

import 'enum/lets_play_enum.dart';
import 'social_user.dart';

part 'conversation.freezed.dart';

@freezed
abstract class Conversation with _$Conversation {
  const factory Conversation({
    @Default(Conversation.defaultId) String id,
    @Default(Conversation.defaultPeer) SocialUser peer,
    @Default(Conversation.defaultLastMessage) String? lastMessage,
    @Default(Conversation.defaultLastMessageAt) DateTime? lastMessageAt,
    @Default(Conversation.defaultUnreadCount) int unreadCount,
    @Default(Conversation.defaultUpdatedAt) DateTime? updatedAt,
  }) = _Conversation;

  static const defaultId = '';
  static const defaultPeer = SocialUser();
  static const String? defaultLastMessage = null;
  static const DateTime? defaultLastMessageAt = null;
  static const defaultUnreadCount = 0;
  static const DateTime? defaultUpdatedAt = null;
}

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    @Default(ChatMessage.defaultId) String id,
    @Default(ChatMessage.defaultConversationId) String conversationId,
    @Default(ChatMessage.defaultSenderId) String senderId,
    @Default(ChatMessage.defaultSenderDisplayName) String senderDisplayName,
    @Default(ChatMessage.defaultText) String text,
    @Default(ChatMessage.defaultReferencePlacementId) String? referencePlacementId,
    @Default(ChatMessage.defaultSequence) int sequence,
    @Default(ChatMessage.defaultState) MessageState state,
    @Default(ChatMessage.defaultCreatedAt) DateTime? createdAt,
  }) = _ChatMessage;

  static const defaultId = '';
  static const defaultConversationId = '';
  static const defaultSenderId = '';
  static const defaultSenderDisplayName = '';
  static const defaultText = '';
  static const String? defaultReferencePlacementId = null;
  static const defaultSequence = 0;
  static const defaultState = MessageState.unknown;
  static const DateTime? defaultCreatedAt = null;
}

@freezed
abstract class UnreadSummary with _$UnreadSummary {
  const factory UnreadSummary({
    @Default(UnreadSummary.defaultConversationUnreadTotal) int conversationUnreadTotal,
    @Default(UnreadSummary.defaultNotificationUnreadTotal) int notificationUnreadTotal,
  }) = _UnreadSummary;

  static const defaultConversationUnreadTotal = 0;
  static const defaultNotificationUnreadTotal = 0;
}
