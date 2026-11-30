import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'chat_event.freezed.dart';

abstract class ChatEvent extends BaseBlocEvent {
  const ChatEvent();
}

@freezed
abstract class ChatInitiated extends ChatEvent with _$ChatInitiated {
  const ChatInitiated._();

  const factory ChatInitiated({
    required String peerDisplayName,
    String? conversationId,
    String? peerUserId,
    String? peerAvatarUrl,
    PhotoPlacement? referencePlacement,
  }) = _ChatInitiated;
}

@freezed
abstract class ChatRefreshed extends ChatEvent with _$ChatRefreshed {
  const ChatRefreshed._();

  const factory ChatRefreshed() = _ChatRefreshed;
}

@freezed
abstract class ChatMessageSent extends ChatEvent with _$ChatMessageSent {
  const ChatMessageSent._();

  const factory ChatMessageSent({
    required String text,
  }) = _ChatMessageSent;
}

@freezed
abstract class ChatMessageRecalled extends ChatEvent with _$ChatMessageRecalled {
  const ChatMessageRecalled._();

  const factory ChatMessageRecalled({
    required String messageId,
  }) = _ChatMessageRecalled;
}

@freezed
abstract class ChatReferenceCleared extends ChatEvent with _$ChatReferenceCleared {
  const ChatReferenceCleared._();

  const factory ChatReferenceCleared() = _ChatReferenceCleared;
}

@freezed
abstract class ChatPeerBlockToggled extends ChatEvent with _$ChatPeerBlockToggled {
  const ChatPeerBlockToggled._();

  const factory ChatPeerBlockToggled() = _ChatPeerBlockToggled;
}

@freezed
abstract class ChatFriendRequestSent extends ChatEvent with _$ChatFriendRequestSent {
  const ChatFriendRequestSent._();

  const factory ChatFriendRequestSent() = _ChatFriendRequestSent;
}
