import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../app.dart';
import 'inbox_event.dart';
import 'inbox_state.dart';

@Injectable()
class InboxBloc extends BaseBloc<InboxEvent, InboxState> {
  InboxBloc(
    this._getConversationsUseCase,
    this._getFriendsOverviewUseCase,
    this._openDirectConversationUseCase,
  ) : super(const InboxState()) {
    on<InboxInitiated>(_onInitiated, transformer: exhaustMap());
    on<InboxRefreshed>(_onRefreshed, transformer: exhaustMap());
    on<InboxDirectChatOpened>(_onDirectChatOpened, transformer: exhaustMap());
  }

  final GetConversationsUseCase _getConversationsUseCase;
  final GetFriendsOverviewUseCase _getFriendsOverviewUseCase;
  final OpenDirectConversationUseCase _openDirectConversationUseCase;

  Future<void> _onInitiated(
    InboxInitiated event,
    Emitter<InboxState> emit,
  ) async {
    await _loadInbox(emit, showLoadingIndicator: true);
  }

  Future<void> _onRefreshed(
    InboxRefreshed event,
    Emitter<InboxState> emit,
  ) async {
    await _loadInbox(emit, showLoadingIndicator: false);
  }

  Future<void> _loadInbox(
    Emitter<InboxState> emit, {
    required bool showLoadingIndicator,
  }) async {
    if (showLoadingIndicator) {
      emit(state.copyWith(isLoading: true, errorMessage: ''));
    }

    await runBlocCatching(
      handleLoading: false,
      handleError: false,
      handleRetry: false,
      action: () async {
        final convOutput = await _getConversationsUseCase.execute(
          const GetConversationsInput(),
        );
        var friends = state.friends;
        try {
          final friendOutput = await _getFriendsOverviewUseCase.execute(
            const GetFriendsOverviewInput(),
          );
          friends = friendOutput.friends;
        } catch (_) {
          // Guest or unauthenticated sessions may not have friends overview access.
        }

        if (emit.isDone) {
          return;
        }

        final sorted = [...convOutput.conversations]..sort((a, b) {
            final aTime = a.lastMessageAt ?? a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final bTime = b.lastMessageAt ?? b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);

            return bTime.compareTo(aTime);
          });

        emit(
          state.copyWith(
            conversations: sorted,
            friends: friends,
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

  Future<void> _onDirectChatOpened(
    InboxDirectChatOpened event,
    Emitter<InboxState> emit,
  ) async {
    await runBlocCatching(
      handleLoading: false,
      handleError: true,
      handleRetry: false,
      action: () async {
        final output = await _openDirectConversationUseCase.execute(
          OpenDirectConversationInput(peerUserId: event.peerUserId),
        );
        await navigator.push(
          AppRouteInfo.chat(
            conversationId: output.conversation.id,
            peerUserId: event.peerUserId,
            peerDisplayName: event.peerDisplayName,
            peerAvatarUrl: event.peerAvatarUrl,
          ),
        );
        await _loadInbox(emit, showLoadingIndicator: false);
      },
    );
  }
}
