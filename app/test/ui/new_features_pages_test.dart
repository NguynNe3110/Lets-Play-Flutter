import 'dart:async';

import 'package:app/app.dart';
import 'package:app/ui/notifications/bloc/notifications_bloc.dart';
import 'package:app/ui/notifications/bloc/notifications_event.dart';
import 'package:app/ui/notifications/bloc/notifications_state.dart';
import 'package:app/ui/room/bloc/rooms_bloc.dart';
import 'package:app/ui/room/bloc/rooms_event.dart';
import 'package:app/ui/room/bloc/rooms_state.dart';
import 'package:app/ui/room_detail/bloc/room_detail_bloc.dart';
import 'package:app/ui/room_detail/bloc/room_detail_event.dart';
import 'package:app/ui/room_detail/bloc/room_detail_state.dart';
import 'package:app/ui/settings/bloc/settings_bloc.dart';
import 'package:app/ui/settings/bloc/settings_event.dart';
import 'package:app/ui/settings/bloc/settings_state.dart';
import 'package:app/ui/timeline/bloc/timeline_bloc.dart';
import 'package:app/ui/timeline/bloc/timeline_event.dart';
import 'package:app/ui/timeline/bloc/timeline_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAppBloc extends MockBloc<AppEvent, AppState> implements AppBloc {}

class _MockCommonBloc extends MockBloc<CommonEvent, CommonState> implements CommonBloc {}

class _MockRoomsBloc extends MockBloc<RoomsEvent, RoomsState> implements RoomsBloc {}

class _MockRoomDetailBloc extends MockBloc<RoomDetailEvent, RoomDetailState> implements RoomDetailBloc {}

class _MockTimelineBloc extends MockBloc<TimelineEvent, TimelineState>
    implements TimelineBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState>
    implements NotificationsBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

Widget _wrapPage(Widget page, {double textScale = 1}) {
  return ScreenUtilInit(
    designSize: const Size(
      DeviceConstants.designDeviceWidth,
      DeviceConstants.designDeviceHeight,
    ),
    builder: (context, _) => MaterialApp(
      theme: lightTheme,
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Builder(
        builder: (context) {
          AppDimen.of(context);

          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 24),
              textScaler: TextScaler.linear(textScale),
            ),
            child: BlocProvider<AppBloc>.value(
              value: GetIt.instance.get<AppBloc>(),
              child: TickerMode(enabled: false, child: page),
            ),
          );
        },
      ),
    ),
  );
}

void main() {
  late _MockAppNavigator navigator;
  late _MockAppBloc appBloc;
  late _MockCommonBloc commonBloc;
  late _MockRoomsBloc roomsBloc;
  late _MockTimelineBloc timelineBloc;
  late _MockNotificationsBloc notificationsBloc;
  late _MockSettingsBloc settingsBloc;

  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['regular', 'medium', 'semi_bold', 'bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/be_vietnam_pro_$weight.ttf'),
      );
    }
    await loader.load();
  });

  setUp(() async {
    await GetIt.instance.reset();
    navigator = _MockAppNavigator();
    appBloc = _MockAppBloc();
    commonBloc = _MockCommonBloc();
    roomsBloc = _MockRoomsBloc();
    timelineBloc = _MockTimelineBloc();
    notificationsBloc = _MockNotificationsBloc();
    settingsBloc = _MockSettingsBloc();

    when(() => appBloc.state).thenReturn(const AppState());
    when(() => commonBloc.state).thenReturn(const CommonState());

    GetIt.instance.registerSingleton<AppNavigator>(navigator);
    GetIt.instance.registerSingleton<AppBloc>(appBloc);
    GetIt.instance.registerSingleton<CommonBloc>(commonBloc);
    GetIt.instance.registerFactory<RoomsBloc>(() => roomsBloc);
    GetIt.instance.registerFactory<TimelineBloc>(() => timelineBloc);
    GetIt.instance.registerFactory<NotificationsBloc>(() => notificationsBloc);
    GetIt.instance.registerFactory<SettingsBloc>(() => settingsBloc);
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('RoomsPage renders status dropdown, join action, and room cards', (tester) async {
    when(() => roomsBloc.state).thenReturn(
      const RoomsState(
        isLoading: false,
        rooms: [
          AccountRoom(
            id: 'r1',
            name: 'Chuyến đi Đà Lạt',
            inviteCode: 'DALAT1',
            status: RoomStatus.open,
            memberCount: 4,
          ),
        ],
      ),
    );

    await tester.pumpWidget(_wrapPage(const RoomsPage()));
    await tester.pumpAndSettle();

    expect(find.byType(DropdownButton<RoomsFilter>), findsOneWidget);
    expect(find.text('Đang hoạt động (1)'), findsOneWidget);
    expect(find.text('Nhập mã'), findsOneWidget);
    expect(find.byType(AppFilterChips<RoomsFilter>), findsNothing);
    expect(find.text('Chuyến đi Đà Lạt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Leaving a room closes the members sheet before navigating back', (tester) async {
    final detailBloc = _MockRoomDetailBloc();
    final states = StreamController<RoomDetailState>();
    addTearDown(states.close);
    const initial = RoomDetailState(isLoading: false, room: Room(id: 'room-test', name: 'Kèo cuối tuần'));
    whenListen(detailBloc, states.stream, initialState: initial);
    when(() => navigator.pop()).thenAnswer((_) async => true);
    GetIt.instance.registerFactory<RoomDetailBloc>(() => detailBloc);
    await tester.pumpWidget(_wrapPage(const RoomDetailPage(roomId: 'room-test')));
    await tester.pumpAndSettle();
    expect(find.text('Đề xuất'), findsOneWidget);
    expect(find.text('Chia tiền'), findsOneWidget);
    expect(find.text('Album'), findsOneWidget);
    await tester.tap(find.text('Thành viên - 0'));
    await tester.pumpAndSettle();
    expect(find.text('Thành viên & kèo'), findsOneWidget);
    states.add(initial.copyWith(shouldPop: true));
    await tester.pumpAndSettle();
    expect(find.text('Thành viên & kèo'), findsNothing);
    verify(() => navigator.pop()).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TimelinePage renders month calendar and layout toggle', (tester) async {
    when(() => timelineBloc.state).thenReturn(
      TimelineState(
        isLoading: false,
        selectedMonthKey: '2026-11',
        moments: [
          Moment(
            momentId: 'm1',
            caption: 'Cà phê sáng',
            publishedAt: DateTime(2026, 11, 20),
          ),
        ],
      ),
    );

    await tester.pumpWidget(_wrapPage(const TimelinePage()));
    await tester.pumpAndSettle();

    expect(find.text('T2'), findsOneWidget);
    expect(find.text('CN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0, 600.0]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('RoomsPage & TimelinePage headers fit $width at $textScale', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => roomsBloc.state).thenReturn(const RoomsState(isLoading: false));
        when(() => timelineBloc.state).thenReturn(const TimelineState(isLoading: false));

        for (final page in const <Widget>[RoomsPage(), TimelinePage()]) {
          await tester.pumpWidget(_wrapPage(page, textScale: textScale));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final headerRect = tester.getRect(find.byType(KeoAppHeader));
          final bodyRect = tester.getRect(
            find
                .descendant(
                  of: find.byType(Shimmer),
                  matching: find.byType(SafeArea),
                )
                .first,
          );
          expect(bodyRect.top, greaterThanOrEqualTo(headerRect.bottom));
        }
      });
    }
  }

  testWidgets('NotificationsPage renders friend requests and room notifications', (tester) async {
    when(() => notificationsBloc.state).thenReturn(
      const NotificationsState(
        isLoading: false,
        incomingRequests: [
          FriendRequest(id: 'req-1', senderDisplayName: 'Linh'),
        ],
        notifications: [
          AggregatedNotification(
            id: 'n1',
            roomId: 'r1',
            roomName: 'Đà Lạt',
            title: 'Có chi tiêu mới',
            body: 'An vừa thêm 120.000đ',
            read: false,
          ),
        ],
      ),
    );

    await tester.pumpWidget(_wrapPage(const NotificationsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Linh'), findsOneWidget);
    expect(find.text('Có chi tiêu mới'), findsOneWidget);
    expect(find.text('Đà Lạt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SettingsPage renders account, base theme/language toggles, friends, logout',
      (tester) async {
    when(() => settingsBloc.state).thenReturn(
      const SettingsState(
        isLoading: false,
        isLoggedIn: true,
        account: Account(id: 'u1', displayName: 'Minh', email: 'minh@keo.app'),
        friends: [Friend(accountId: 'f1', displayName: 'An')],
      ),
    );

    await tester.pumpWidget(_wrapPage(const SettingsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Minh'), findsOneWidget);
    expect(find.text('minh@keo.app'), findsOneWidget);
    expect(find.text('Mã kết bạn của bạn'), findsOneWidget);
    expect(find.text('u1'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('An'), 200);
    expect(find.text('An'), findsOneWidget);
    await tester.scrollUntilVisible(find.text(S.current.logout), 200);
    expect(find.text(S.current.logout), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
