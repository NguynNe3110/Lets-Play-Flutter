import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'chat_state.freezed.dart';

@freezed
abstract class ChatState extends BaseBlocState with _$ChatState {
  const ChatState._();

  const factory ChatState({
    @Default(false) bool isLoading,
    @Default(false) bool isSending,
    String? conversationId,
    String? peerUserId,
    @Default('') String peerDisplayName,
    String? peerAvatarUrl,
    String? currentAccountId,
    @Default(<ChatMessage>[]) List<ChatMessage> messages,
    @Default(<String, PhotoPlacement>{}) Map<String, PhotoPlacement> placementMap,
    PhotoPlacement? pendingReference,
    @Default(false) bool isPeerBlocked,
    @Default(false) bool isPeerFriend,
    @Default('') String toastMessage,
    @Default('') String errorMessage,
  }) = _ChatState;
}
