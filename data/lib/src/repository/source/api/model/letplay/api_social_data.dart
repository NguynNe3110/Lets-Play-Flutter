import 'package:freezed_annotation/freezed_annotation.dart';

import 'api_moment_data.dart';

part 'api_social_data.freezed.dart';
part 'api_social_data.g.dart';

@freezed
abstract class ApiFriendData with _$ApiFriendData {
  const ApiFriendData._();

  const factory ApiFriendData({
    @JsonKey(name: 'friendshipId') String? friendshipId,
    @JsonKey(name: 'accountId') String? accountId,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'avatarUrl') String? avatarUrl,
    @JsonKey(name: 'friendsSince') String? friendsSince,
  }) = _ApiFriendData;

  factory ApiFriendData.fromJson(Map<String, dynamic> json) =>
      _$ApiFriendDataFromJson(json);
}

@freezed
abstract class ApiFriendRequestData with _$ApiFriendRequestData {
  const ApiFriendRequestData._();

  const factory ApiFriendRequestData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'senderAccountId') String? senderAccountId,
    @JsonKey(name: 'senderDisplayName') String? senderDisplayName,
    @JsonKey(name: 'receiverAccountId') String? receiverAccountId,
    @JsonKey(name: 'receiverDisplayName') String? receiverDisplayName,
    @JsonKey(name: 'status') String? status,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ApiFriendRequestData;

  factory ApiFriendRequestData.fromJson(Map<String, dynamic> json) =>
      _$ApiFriendRequestDataFromJson(json);
}

@freezed
abstract class ApiFriendRequestsData with _$ApiFriendRequestsData {
  const ApiFriendRequestsData._();

  const factory ApiFriendRequestsData({
    @JsonKey(name: 'incoming') List<ApiFriendRequestData>? incoming,
    @JsonKey(name: 'outgoing') List<ApiFriendRequestData>? outgoing,
  }) = _ApiFriendRequestsData;

  factory ApiFriendRequestsData.fromJson(Map<String, dynamic> json) =>
      _$ApiFriendRequestsDataFromJson(json);
}

@freezed
abstract class ApiBlockedUserData with _$ApiBlockedUserData {
  const ApiBlockedUserData._();

  const factory ApiBlockedUserData({
    @JsonKey(name: 'blockId') String? blockId,
    @JsonKey(name: 'blockedAccountId') String? blockedAccountId,
    @JsonKey(name: 'blockedDisplayName') String? blockedDisplayName,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ApiBlockedUserData;

  factory ApiBlockedUserData.fromJson(Map<String, dynamic> json) =>
      _$ApiBlockedUserDataFromJson(json);
}

@freezed
abstract class ApiConversationData with _$ApiConversationData {
  const ApiConversationData._();

  const factory ApiConversationData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'peer') ApiSocialUserData? peer,
    @JsonKey(name: 'lastMessage') String? lastMessage,
    @JsonKey(name: 'lastMessageAt') String? lastMessageAt,
    @JsonKey(name: 'unreadCount') int? unreadCount,
    @JsonKey(name: 'updatedAt') String? updatedAt,
  }) = _ApiConversationData;

  factory ApiConversationData.fromJson(Map<String, dynamic> json) =>
      _$ApiConversationDataFromJson(json);
}

@freezed
abstract class ApiChatMessageData with _$ApiChatMessageData {
  const ApiChatMessageData._();

  const factory ApiChatMessageData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'conversationId') String? conversationId,
    @JsonKey(name: 'senderId') String? senderId,
    @JsonKey(name: 'senderDisplayName') String? senderDisplayName,
    @JsonKey(name: 'text') String? text,
    @JsonKey(name: 'referencePlacementId') String? referencePlacementId,
    @JsonKey(name: 'sequence') int? sequence,
    @JsonKey(name: 'state') String? state,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ApiChatMessageData;

  factory ApiChatMessageData.fromJson(Map<String, dynamic> json) =>
      _$ApiChatMessageDataFromJson(json);
}

@freezed
abstract class ApiUnreadSummaryData with _$ApiUnreadSummaryData {
  const ApiUnreadSummaryData._();

  const factory ApiUnreadSummaryData({
    @JsonKey(name: 'conversationUnreadTotal') int? conversationUnreadTotal,
    @JsonKey(name: 'notificationUnreadTotal') int? notificationUnreadTotal,
  }) = _ApiUnreadSummaryData;

  factory ApiUnreadSummaryData.fromJson(Map<String, dynamic> json) =>
      _$ApiUnreadSummaryDataFromJson(json);
}
