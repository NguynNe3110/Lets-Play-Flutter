import 'package:app/app.dart';
import 'package:app/ui/chat/bloc/chat_bloc.dart';
import 'package:app/ui/chat/bloc/chat_event.dart';
import 'package:app/ui/chat/bloc/chat_state.dart';
import 'package:app/ui/inbox/bloc/inbox_bloc.dart';
import 'package:app/ui/inbox/bloc/inbox_event.dart';
import 'package:app/ui/inbox/bloc/inbox_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockInboxBloc extends MockBloc<InboxEvent, InboxState> implements InboxBloc {}

class _MockChatBloc extends MockBloc<ChatEvent, ChatState> implements ChatBloc {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAppBloc extends MockBloc<AppEvent, AppState> implements AppBloc {}

class _MockCommonBloc extends MockBloc<CommonEvent, CommonState> implements CommonBloc {}

void main() {
  late _MockInboxBloc inboxBloc;
  late _MockChatBloc chatBloc;
  late _MockAppNavigator navigator;
  late _MockAppBloc appBloc;
  late _MockCommonBloc commonBloc;

  setUpAll(() {
    registerFallbackValue(const InboxInitiated());
    registerFallbackValue(const ChatInitiated(peerDisplayName: ''));
    registerFallbackValue(
      const ChatMessage(id: 'm0', senderId: 'u0', text: ''),
    );
  });

  setUp(() async {
    await GetIt.instance.reset();
    inboxBloc = _MockInboxBloc();
    chatBloc = _MockChatBloc();
    navigator = _MockAppNavigator();
    appBloc = _MockAppBloc();
    commonBloc = _MockCommonBloc();

    when(() => appBloc.state).thenReturn(const AppState());
    when(() => commonBloc.state).thenReturn(const CommonState());

    GetIt.instance.registerFactory<InboxBloc>(() => inboxBloc);
    GetIt.instance.registerFactory<ChatBloc>(() => chatBloc);
    GetIt.instance.registerSingleton<AppNavigator>(navigator);
    GetIt.instance.registerSingleton<AppBloc>(appBloc);
    GetIt.instance.registerSingleton<CommonBloc>(commonBloc);
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Widget wrapWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: child,
      ),
    );
  }

  testWidgets('InboxPage renders conversation items and unread badge', (tester) async {
    when(() => inboxBloc.state).thenReturn(
      const InboxState(
        conversations: [
          Conversation(
            id: 'conv-1',
            peer: SocialUser(id: 'u-2', displayName: 'Minh'),
            lastMessage: 'Tối nay đi đâu?',
            unreadCount: 3,
          ),
        ],
      ),
    );

    await tester.pumpWidget(wrapWidget(const InboxPage()));
    await tester.pump();

    expect(find.text('Tin nhắn'), findsOneWidget);
    expect(find.text('Minh'), findsOneWidget);
    expect(find.text('Tối nay đi đâu?'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('ChatPage displays privacy subtitle, sent & recalled messages, and sends text',
      (tester) async {
    const sentMsg = ChatMessage(
      id: 'msg-1',
      conversationId: 'conv-1',
      senderId: 'me-1',
      text: 'Chào Minh',
      sequence: 1,
      state: MessageState.sent,
    );
    const recalledMsg = ChatMessage(
      id: 'msg-2',
      conversationId: 'conv-1',
      senderId: 'u-2',
      text: '',
      sequence: 2,
      state: MessageState.recalled,
    );

    when(() => chatBloc.state).thenReturn(
      const ChatState(
        conversationId: 'conv-1',
        peerUserId: 'u-2',
        peerDisplayName: 'Minh',
        currentAccountId: 'me-1',
        messages: [sentMsg, recalledMsg],
      ),
    );
    when(() => chatBloc.isMine(sentMsg)).thenReturn(true);
    when(() => chatBloc.isMine(recalledMsg)).thenReturn(false);

    await tester.pumpWidget(
      wrapWidget(
        const ChatPage(
          conversationId: 'conv-1',
          peerUserId: 'u-2',
          peerDisplayName: 'Minh',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Minh'), findsOneWidget);
    expect(find.text('Chỉ hai bạn đọc được · chủ phòng không xem'), findsOneWidget);
    expect(find.text('Chào Minh'), findsOneWidget);
    expect(find.text('Tin nhắn đã được thu hồi'), findsOneWidget);
    expect(find.text('Thu hồi'), findsOneWidget);

    await tester.tap(find.text('Thu hồi'));
    verify(() => chatBloc.add(const ChatMessageRecalled(messageId: 'msg-1'))).called(1);

    await tester.enterText(find.byType(TextField), 'Hẹn 7h nhé');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    verify(() => chatBloc.add(const ChatMessageSent(text: 'Hẹn 7h nhé'))).called(1);
  });
}
