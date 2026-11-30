import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/app.dart';
import 'package:app/ui/camera_home/bloc/camera_home_bloc.dart';
import 'package:app/ui/camera_home/bloc/camera_home_event.dart';
import 'package:app/ui/camera_home/bloc/camera_home_state.dart';
import 'package:app/ui/inbox/bloc/inbox_bloc.dart';
import 'package:app/ui/inbox/bloc/inbox_event.dart';
import 'package:app/ui/inbox/bloc/inbox_state.dart';
import 'package:app/ui/room/bloc/rooms_bloc.dart';
import 'package:app/ui/room/bloc/rooms_event.dart';
import 'package:app/ui/room/bloc/rooms_state.dart';
import 'package:app/ui/timeline/bloc/timeline_bloc.dart';
import 'package:app/ui/timeline/bloc/timeline_event.dart';
import 'package:app/ui/timeline/bloc/timeline_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAppBloc extends MockBloc<AppEvent, AppState> implements AppBloc {}

class _MockCommonBloc extends MockBloc<CommonEvent, CommonState> implements CommonBloc {}

class _MockCameraHomeBloc extends MockBloc<CameraHomeEvent, CameraHomeState>
    implements CameraHomeBloc {}

class _MockRoomsBloc extends MockBloc<RoomsEvent, RoomsState> implements RoomsBloc {}

class _MockInboxBloc extends MockBloc<InboxEvent, InboxState> implements InboxBloc {}

class _MockTimelineBloc extends MockBloc<TimelineEvent, TimelineState>
    implements TimelineBloc {}

Widget _app(Widget page, {double textScale = 1}) {
  return ScreenUtilInit(
    designSize: const Size(
      DeviceConstants.designDeviceWidth,
      DeviceConstants.designDeviceHeight,
    ),
    builder: (context, child) => MaterialApp(
      theme: lightTheme,
      home: Builder(
        builder: (context) {
          AppDimen.of(context);

          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 24),
              textScaler: TextScaler.linear(textScale),
            ),
            child: RepaintBoundary(
              key: const Key('preview'),
              // CommonScaffold's shimmer runs continuously; freeze it here.
              child: TickerMode(enabled: false, child: page),
            ),
          );
        },
      ),
    ),
  );
}

Future<void> _registerMockBlocs() async {
  await GetIt.instance.reset();

  final navigator = _MockAppNavigator();
  final appBloc = _MockAppBloc();
  final commonBloc = _MockCommonBloc();
  final cameraHomeBloc = _MockCameraHomeBloc();
  final roomsBloc = _MockRoomsBloc();
  final inboxBloc = _MockInboxBloc();
  final timelineBloc = _MockTimelineBloc();

  when(() => appBloc.state).thenReturn(const AppState());
  when(() => commonBloc.state).thenReturn(const CommonState());
  when(() => cameraHomeBloc.state).thenReturn(const CameraHomeState());
  when(() => roomsBloc.state).thenReturn(const RoomsState(isLoading: false));
  when(() => inboxBloc.state).thenReturn(const InboxState());
  when(() => timelineBloc.state).thenReturn(const TimelineState(isLoading: false));

  GetIt.instance.registerSingleton<AppNavigator>(navigator);
  GetIt.instance.registerSingleton<AppBloc>(appBloc);
  GetIt.instance.registerSingleton<CommonBloc>(commonBloc);
  GetIt.instance.registerFactory<CameraHomeBloc>(() => cameraHomeBloc);
  GetIt.instance.registerFactory<RoomsBloc>(() => roomsBloc);
  GetIt.instance.registerFactory<InboxBloc>(() => inboxBloc);
  GetIt.instance.registerFactory<TimelineBloc>(() => timelineBloc);
}

void main() {
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['regular', 'medium', 'semi_bold', 'bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/be_vietnam_pro_$weight.ttf'),
      );
    }
    await loader.load();
  });

  testWidgets('main tab header forwards notification and profile actions', (
    tester,
  ) async {
    var notificationsPressed = 0;
    var profilePressed = 0;

    await tester.pumpWidget(
      _app(
        Scaffold(
          appBar: MainTabAppBar(
            title: 'Kèo của mình',
            profileName: 'An',
            hasUnreadNotifications: true,
            onNotificationsPressed: () => notificationsPressed++,
            onProfilePressed: () => profilePressed++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kèo của mình'), findsOneWidget);
    expect(find.byType(KeoFriendsPill), findsNothing);
    expect(find.byType(AppBadge), findsOneWidget);
    await tester.tap(find.byTooltip('Thông báo mới'));
    await tester.tap(find.byType(AppAvatar));
    expect(notificationsPressed, 1);
    expect(profilePressed, 1);
  });

  testWidgets('Home opens and dismisses the friends popup', (tester) async {
    await _registerMockBlocs();
    addTearDown(GetIt.instance.reset);
    await tester.pumpWidget(_app(const CameraHomePage()));
    await tester.pumpAndSettle();

    expect(find.byType(KeoFriendsPill), findsOneWidget);
    await tester.tap(find.byType(KeoFriendsPill));
    await tester.pumpAndSettle();
    expect(find.text('Danh sách bạn bè'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.text('Danh sách bạn bè'), findsNothing);
    expect(find.byType(KeoFriendsPill), findsOneWidget);
  });

  testWidgets('shared actions open their sheets', (tester) async {
    await tester.pumpWidget(
      _app(const Scaffold(appBar: MainTabAppBar(title: 'Tin nhắn'))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Thông báo'));
    await tester.pumpAndSettle();
    expect(find.text('Thông báo của bạn'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppAvatar));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có thông tin tài khoản.'), findsOneWidget);
  });

  for (final width in [320.0, 390.0, 600.0]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('headers fit width $width at text scale $textScale', (
        tester,
      ) async {
        await _registerMockBlocs();
        addTearDown(GetIt.instance.reset);

        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final page in [
          const CameraHomePage(),
          const RoomsPage(),
          const InboxPage(),
          const TimelinePage(),
        ]) {
          await tester.pumpWidget(_app(page, textScale: textScale));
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

          if (const bool.fromEnvironment('CAPTURE_HEADER_PREVIEW')) {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const Key('preview')),
            );
            await tester.runAsync(() async {
              final image = await boundary.toImage();
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File(
                'build/header_previews/${page.runtimeType}_${width}_$textScale.png',
              );
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
        }
      });
    }
  }
}
