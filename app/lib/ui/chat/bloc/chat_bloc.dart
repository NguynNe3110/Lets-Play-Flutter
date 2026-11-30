import 'dart:async';
import 'dart:math';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../app.dart';
import 'chat_event.dart';
import 'chat_state.dart';

@Injectable()
class ChatBloc extends BaseBloc<ChatEvent, ChatState> {
  ChatBloc(
    this._openDirectConversationUseCase,
    this._getConversationMessagesUseCase,
    this._sendChatMessageUseCase,
    this._markConversationReadUseCase,
    this._recallChatMessageUseCase,
    this._getCameraHomeDataUseCase,
    this._updateBlockStatusUseCase,
    this._sendFriendRequestUseCase,
  ) : super(const ChatState()) {
    on<ChatInitiated>(_onInitiated, transformer: exhaustMap());
    on<ChatRefreshed>(_onRefreshed, transformer: exhaustMap());
    on<ChatMessageSent>(_onMessageSent, transformer: exhaustMap());
    on<ChatMessageRecalled>(_onMessageRecalled);
    on<ChatReferenceCleared>(_onReferenceCleared);
    on<ChatPeerBlockToggled>(_onPeerBlockToggled, transformer: exhaustMap());
    on<ChatFriendRequestSent>(_onFriendRequestSent, transformer: exhaustMap());
  }

  final OpenDirectConversationUseCase _openDirectConversationUseCase;
  final GetConversationMessagesUseCase _getConversationMessagesUseCase;
  final SendChatMessageUseCase _sendChatMessageUseCase;
  final MarkConversationReadUseCase _markConversationReadUseCase;
  final RecallChatMessageUseCase _recallChatMessageUseCase;
  final GetCameraHomeDataUseCase _getCameraHomeDataUseCase;
  final UpdateBlockStatusUseCase _updateBlockStatusUseCase;
  final SendFriendRequestUseCase _sendFriendRequestUseCase;

  final Random _random = Random();

  bool isMine(ChatMessage message) {
    final accountId = state.currentAccountId;
    if (accountId != null && accountId.isNotEmpty) {
      return message.senderId == accountId;
    }
    final peerId = state.peerUserId;
    if (peerId != null && peerId.isNotEmpty) {
      return message.senderId != peerId;
    }

    return false;
  }

  Future<void> _onInitiated(
    ChatInitiated event,
    Emitter<ChatState> emit,
  ) async {
    final seededMap = <String, PhotoPlacement>{};
    if (event.referencePlacement != null &&
        event.referencePlacement!.placementId.isNotEmpty) {
      seededMap[event.referencePlacement!.placementId] = event.referencePlacement!;
    }

    emit(
      state.copyWith(
        isLoading: true,
        conversationId: event.conversationId,
        peerUserId: event.peerUserId,
        peerDisplayName: event.peerDisplayName,
        peerAvatarUrl: event.peerAvatarUrl,
        pendingReference: event.referencePlacement,
        placementMap: seededMap,
        errorMessage: '',
        toastMessage: '',
      ),
    );

    await _loadConversation(emit);
  }

  Future<void> _onRefreshed(
    ChatRefreshed event,
    Emitter<ChatState> emit,
  ) async {
    await _loadConversation(emit);
  }

  Future<void> _loadConversation(Emitter<ChatState> emit) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final nextMap = Map<String, PhotoPlacement>.from(state.placementMap);
        var currentAccountId = state.currentAccountId;
        var isPeerFriend = state.isPeerFriend;
        var isPeerBlocked = state.isPeerBlocked;

        try {
          final homeOutput = await _getCameraHomeDataUseCase.execute(
            const GetCameraHomeDataInput(),
          );
          currentAccountId = homeOutput.account?.id;
          for (final item in homeOutput.feed) {
            if (item.placementId.isNotEmpty) {
              nextMap[item.placementId] = item;
            }
          }
          final peerId = state.peerUserId;
          if (peerId != null && peerId.isNotEmpty) {
            isPeerFriend = homeOutput.friends.any((f) => f.accountId == peerId);
            isPeerBlocked =
                homeOutput.blockedUsers.any((b) => b.blockedAccountId == peerId);
          }
        } catch (_) {
          // Guest or offline contexts can still view direct conversation messages.
        }

        var convId = state.conversationId;
        if ((convId == null || convId.isEmpty) &&
            state.peerUserId != null &&
            state.peerUserId!.isNotEmpty) {
          final opened = await _openDirectConversationUseCase.execute(
            OpenDirectConversationInput(peerUserId: state.peerUserId!),
          );
          convId = opened.conversation.id;
        }

        var messages = state.messages;
        if (convId != null && convId.isNotEmpty) {
          final msgOutput = await _getConversationMessagesUseCase.execute(
            GetConversationMessagesInput(conversationId: convId),
          );
          messages = [...msgOutput.messages]..sort((a, b) => a.sequence.compareTo(b.sequence));
          if (messages.isNotEmpty) {
            try {
              await _markConversationReadUseCase.execute(
                MarkConversationReadInput(
                  conversationId: convId,
                  lastReadSequence: messages.last.sequence,
                ),
              );
            } catch (_) {
              // Non-critical watermark failure should not block rendering messages.
            }
          }
        }

        if (emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            conversationId: convId,
            currentAccountId: currentAccountId,
            placementMap: nextMap,
            messages: messages,
            isPeerFriend: isPeerFriend,
            isPeerBlocked: isPeerBlocked,
            errorMessage: '',
          ),
        );
      },
      doOnError: (exception) async {
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(errorMessage: exceptionMessageMapper.map(exception)));
      },
      doOnEventCompleted: () async {
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(isLoading: false));
      },
    );
  }

  Future<void> _onMessageSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {
    final trimmed = event.text.trim();
    final ref = state.pendingReference;
    if (trimmed.isEmpty && ref == null) {
      return;
    }

    final payloadText = trimmed.isEmpty ? 'Đã trả lời ảnh của bạn' : trimmed;
    emit(state.copyWith(isSending: true, toastMessage: ''));

    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        var convId = state.conversationId;
        if ((convId == null || convId.isEmpty) &&
            state.peerUserId != null &&
            state.peerUserId!.isNotEmpty) {
          final opened = await _openDirectConversationUseCase.execute(
            OpenDirectConversationInput(peerUserId: state.peerUserId!),
          );
          convId = opened.conversation.id;
        }
        if (convId == null || convId.isEmpty) {
          return;
        }

        final sentOutput = await _sendChatMessageUseCase.execute(
          SendChatMessageInput(
            conversationId: convId,
            text: payloadText,
            referencePlacementId: ref?.placementId,
            clientMutationId: _generateMutationId('msg'),
          ),
        );

        final updatedMessages = [...state.messages, sentOutput.message];
        try {
          await _markConversationReadUseCase.execute(
            MarkConversationReadInput(
              conversationId: convId,
              lastReadSequence: sentOutput.message.sequence,
            ),
          );
        } catch (_) {
          // Non-critical watermark failure.
        }

        if (emit.isDone) {
          return;
        }

        emit(
          state.copyWith(
            conversationId: convId,
            messages: updatedMessages,
            pendingReference: null,
          ),
        );
      },
      doOnEventCompleted: () async {
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(isSending: false));
      },
    );
  }

  Future<void> _onMessageRecalled(
    ChatMessageRecalled event,
    Emitter<ChatState> emit,
  ) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _recallChatMessageUseCase.execute(
          RecallChatMessageInput(messageId: event.messageId),
        );
        if (emit.isDone) {
          return;
        }
        final updated = state.messages
            .map(
              (m) => m.id == event.messageId
                  ? m.copyWith(state: MessageState.recalled, text: '')
                  : m,
            )
            .toList(growable: false);
        emit(
          state.copyWith(
            messages: updated,
            toastMessage: 'Đã thu hồi tin nhắn.',
          ),
        );
      },
    );
  }

  void _onReferenceCleared(
    ChatReferenceCleared event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(pendingReference: null));
  }

  Future<void> _onPeerBlockToggled(
    ChatPeerBlockToggled event,
    Emitter<ChatState> emit,
  ) async {
    final peerId = state.peerUserId;
    if (peerId == null || peerId.isEmpty) {
      return;
    }
    final nextBlock = !state.isPeerBlocked;

    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _updateBlockStatusUseCase.execute(
          UpdateBlockStatusInput(
            userId: peerId,
            block: nextBlock,
          ),
        );
        if (emit.isDone) {
          return;
        }
        emit(
          state.copyWith(
            isPeerBlocked: nextBlock,
            toastMessage: nextBlock ? 'Đã chặn người dùng.' : 'Đã bỏ chặn.',
          ),
        );
      },
    );
  }

  Future<void> _onFriendRequestSent(
    ChatFriendRequestSent event,
    Emitter<ChatState> emit,
  ) async {
    final peerId = state.peerUserId;
    if (peerId == null || peerId.isEmpty) {
      return;
    }

    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        await _sendFriendRequestUseCase.execute(
          SendFriendRequestInput(targetAccountId: peerId),
        );
        if (emit.isDone) {
          return;
        }
        emit(state.copyWith(toastMessage: 'Đã gửi lời mời kết bạn.'));
      },
    );
  }

  String _generateMutationId(String prefix) {
    final nowMs = DateTime.now().microsecondsSinceEpoch;
    final salt = _random.nextInt(999999);

    return '$prefix-$nowMs-$salt';
  }
}
