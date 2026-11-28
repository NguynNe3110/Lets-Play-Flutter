import 'package:freezed_annotation/freezed_annotation.dart';

part 'friend.freezed.dart';

@freezed
abstract class Friend with _$Friend {
  const factory Friend({
    @Default(Friend.defaultFriendshipId) String friendshipId,
    @Default(Friend.defaultAccountId) String accountId,
    @Default(Friend.defaultEmail) String email,
    @Default(Friend.defaultDisplayName) String displayName,
    @Default(Friend.defaultAvatarUrl) String? avatarUrl,
    @Default(Friend.defaultFriendsSince) DateTime? friendsSince,
  }) = _Friend;

  static const defaultFriendshipId = '';
  static const defaultAccountId = '';
  static const defaultEmail = '';
  static const defaultDisplayName = '';
  static const String? defaultAvatarUrl = null;
  static const DateTime? defaultFriendsSince = null;
}

/// Friend request. Status is retained as returned by the backend.
@freezed
abstract class FriendRequest with _$FriendRequest {
  const factory FriendRequest({
    @Default(FriendRequest.defaultId) String id,
    @Default(FriendRequest.defaultSenderAccountId) String senderAccountId,
    @Default(FriendRequest.defaultSenderDisplayName) String senderDisplayName,
    @Default(FriendRequest.defaultReceiverAccountId) String receiverAccountId,
    @Default(FriendRequest.defaultReceiverDisplayName) String receiverDisplayName,
    @Default(FriendRequest.defaultStatus) String status,
    @Default(FriendRequest.defaultCreatedAt) DateTime? createdAt,
  }) = _FriendRequest;

  static const defaultId = '';
  static const defaultSenderAccountId = '';
  static const defaultSenderDisplayName = '';
  static const defaultReceiverAccountId = '';
  static const defaultReceiverDisplayName = '';
  static const defaultStatus = '';
  static const DateTime? defaultCreatedAt = null;
}

@freezed
abstract class FriendRequests with _$FriendRequests {
  const factory FriendRequests({
    @Default(FriendRequests.defaultIncoming) List<FriendRequest> incoming,
    @Default(FriendRequests.defaultOutgoing) List<FriendRequest> outgoing,
  }) = _FriendRequests;

  static const defaultIncoming = <FriendRequest>[];
  static const defaultOutgoing = <FriendRequest>[];
}

@freezed
abstract class BlockedUser with _$BlockedUser {
  const factory BlockedUser({
    @Default(BlockedUser.defaultBlockId) String blockId,
    @Default(BlockedUser.defaultBlockedAccountId) String blockedAccountId,
    @Default(BlockedUser.defaultBlockedDisplayName) String blockedDisplayName,
    @Default(BlockedUser.defaultCreatedAt) DateTime? createdAt,
  }) = _BlockedUser;

  static const defaultBlockId = '';
  static const defaultBlockedAccountId = '';
  static const defaultBlockedDisplayName = '';
  static const DateTime? defaultCreatedAt = null;
}
