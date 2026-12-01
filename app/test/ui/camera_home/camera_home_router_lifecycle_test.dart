import 'dart:async';
import 'dart:typed_data';

import 'package:app/app.dart';
import 'package:app/ui/camera_home/bloc/camera_home_bloc.dart';
import 'package:app/ui/camera_home/bloc/camera_home_event.dart';
import 'package:app/ui/camera_home/bloc/camera_home_state.dart';
import 'package:app/ui/camera_home/camera_device_helper.dart';
import 'package:app/ui/inbox/bloc/inbox_bloc.dart';
import 'package:app/ui/inbox/bloc/inbox_event.dart';
import 'package:app/ui/inbox/bloc/inbox_state.dart';
import 'package:app/ui/main/bloc/main.dart';
import 'package:app/ui/room/bloc/rooms_bloc.dart';
import 'package:app/ui/room/bloc/rooms_event.dart';
import 'package:app/ui/room/bloc/rooms_state.dart';
import 'package:app/ui/settings/bloc/settings_bloc.dart';
import 'package:app/ui/settings/bloc/settings_event.dart';
import 'package:app/ui/settings/bloc/settings_state.dart';
import 'package:app/ui/timeline/bloc/timeline_bloc.dart';
import 'package:app/ui/timeline/bloc/timeline_event.dart';
import 'package:app/ui/timeline/bloc/timeline_state.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:camera/camera.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

class _MockAppBloc extends MockBloc<AppEvent, AppState> implements AppBloc {}

class _MockCommonBloc extends MockBloc<CommonEvent, CommonState> implements CommonBloc {}

class _MockMainBloc extends MockBloc<MainEvent, MainState> implements MainBloc {}

class _MockCameraHomeBloc extends MockBloc<CameraHomeEvent, CameraHomeState>
    implements CameraHomeBloc {}

class _MockRoomsBloc extends MockBloc<RoomsEvent, RoomsState> implements RoomsBloc {}

class _MockInboxBloc extends MockBloc<InboxEvent, InboxState> implements InboxBloc {}

class _MockTimelineBloc extends MockBloc<TimelineEvent, TimelineState>
    implements TimelineBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class _MockIsLoggedInUseCase extends Mock implements IsLoggedInUseCase {}

class _FakeControllerHandle implements CameraControllerHandle {
  _FakeControllerHandle({this.initCompleter});

  final Completer<void>? initCompleter;
  bool _initialized = false;
  bool disposed = false;
  FlashMode _flashMode = FlashMode.auto;

  @override
  bool get isInitialized => _initialized && !disposed;

  @override
  Size? get previewSize => const Size(1280, 720);

  @override
  FlashMode get flashMode => _flashMode;

  @override
  Future<void> initialize() async {
    if (initCompleter != null) {
      await initCompleter!.future;
    }
    _initialized = true;
  }

  @override
  Future<void> setFlashMode(FlashMode mode) async {
    _flashMode = mode;
  }

  @override
  Future<Uint8List> takePictureBytes() async => Uint8List(0);

  @override
  Widget buildPreview() => const ColoredBox(
        key: Key('router-fake-camera-preview'),
        color: Colors.black,
      );

  @override
  Future<void> dispose() async {
    disposed = true;
    _initialized = false;
  }
}

class _FakeCameraHelper extends CameraDeviceHelper {
  Completer<void>? nextInitCompleter;
  final List<_FakeControllerHandle> controllers = [];

  int get activeCount => controllers.where((c) => c.isInitialized && !c.disposed).length;

  @override
  Future<List<CameraDescription>> getAvailableCameras() async => const [
        CameraDescription(
          name: '0',
          lensDirection: CameraLensDirection.back,
          sensorOrientation: 90,
        ),
      ];

  @override
  CameraControllerHandle createController(CameraDescription description) {
    final handle = _FakeControllerHandle(initCompleter: nextInitCompleter);
    nextInitCompleter = null;
    controllers.add(handle);
    return handle;
  }
}

void main() {
  testWidgets(
      'AppRouter MainRoute activates camera on CameraHomeRoute, handles tab/route switches, and survives inactive during permission prompt',
      (tester) async {
    await GetIt.instance.reset();
    addTearDown(GetIt.instance.reset);

    final appBloc = _MockAppBloc();
    final commonBloc = _MockCommonBloc();
    final mainBloc = _MockMainBloc();
    final cameraBloc = _MockCameraHomeBloc();
    final roomsBloc = _MockRoomsBloc();
    final inboxBloc = _MockInboxBloc();
    final timelineBloc = _MockTimelineBloc();
    final settingsBloc = _MockSettingsBloc();
    final isLoggedIn = _MockIsLoggedInUseCase();
    final cameraHelper = _FakeCameraHelper();

    when(() => appBloc.state).thenReturn(const AppState());
    when(() => commonBloc.state).thenReturn(const CommonState());
    when(() => mainBloc.state).thenReturn(const MainState());
    when(() => cameraBloc.state).thenReturn(
      const CameraHomeState(viewMode: CameraHomeViewMode.cameraIdle),
    );
    when(() => roomsBloc.state).thenReturn(const RoomsState(isLoading: false));
    when(() => inboxBloc.state).thenReturn(const InboxState());
    when(() => timelineBloc.state).thenReturn(const TimelineState(isLoading: false));
    when(() => settingsBloc.state).thenReturn(const SettingsState(isLoading: false));

    final router = AppRouter();
    final navigator = AppNavigatorImpl(
      router,
      AppPopupInfoMapper(),
      AppRouteInfoMapper(),
    );

    GetIt.instance.registerSingleton<IsLoggedInUseCase>(isLoggedIn);
    GetIt.instance.registerSingleton<AppNavigator>(navigator);
    GetIt.instance.registerSingleton<AppBloc>(appBloc);
    GetIt.instance.registerSingleton<CommonBloc>(commonBloc);
    GetIt.instance.registerSingleton<CameraDeviceHelper>(cameraHelper);
    GetIt.instance.registerFactory<MainBloc>(() => mainBloc);
    GetIt.instance.registerFactory<CameraHomeBloc>(() => cameraBloc);
    GetIt.instance.registerFactory<RoomsBloc>(() => roomsBloc);
    GetIt.instance.registerFactory<InboxBloc>(() => inboxBloc);
    GetIt.instance.registerFactory<TimelineBloc>(() => timelineBloc);
    GetIt.instance.registerFactory<SettingsBloc>(() => settingsBloc);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(
          DeviceConstants.designDeviceWidth,
          DeviceConstants.designDeviceHeight,
        ),
        builder: (_, _) => BlocProvider<AppBloc>.value(
          value: appBloc,
          child: MaterialApp.router(
            theme: lightTheme,
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerDelegate: router.delegate(
              deepLinkBuilder: (_) => const DeepLink([MainRoute()]),
            ),
            routeInformationParser: router.defaultRouteParser(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    // 1. Real AppRouter starts on MainRoute -> HomeTab -> CameraHomeRoute: camera MUST be active.
    expect(router.topRoute.name, CameraHomeRoute.name);
    expect(
      cameraHelper.activeCount,
      1,
      reason: 'hasPage=${find.byType(CameraHomePage).evaluate().length}, '
          'hasSample=${find.byType(CameraSampleArt).evaluate().length}, '
          'controllers=${cameraHelper.controllers.length}',
    );
    expect(find.byKey(const Key('router-fake-camera-preview')), findsOneWidget);

    // 2. Switching to RoomsTab disposes camera; returning to HomeTab re-activates it.
    navigator.navigateToBottomTab(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 50));
    expect(cameraHelper.activeCount, 0);

    navigator.navigateToBottomTab(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 50));
    expect(cameraHelper.activeCount, 1);

    // 3. Pushing SettingsRoute releases camera; popping back re-activates it.
    unawaited(navigator.push(const AppRouteInfo.settings()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(router.topRoute.name, SettingsRoute.name);
    expect(cameraHelper.activeCount, 0);

    await navigator.pop(useRootNavigator: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(router.topRoute.name, CameraHomeRoute.name);
    expect(
      cameraHelper.activeCount,
      1,
      reason: 'controllers=${cameraHelper.controllers.length}, '
          'lastInit=${cameraHelper.controllers.last.isInitialized}, '
          'lastDisposed=${cameraHelper.controllers.last.disposed}',
    );

    // 4. Activity moving to inactive while permission prompt is awaiting initialize()
    // must NOT abort camera activation.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 50));
    expect(cameraHelper.activeCount, 0);

    final permissionCompleter = Completer<void>();
    cameraHelper.nextInitCompleter = permissionCompleter;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    permissionCompleter.complete();
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      cameraHelper.activeCount,
      1,
      reason: 'controllers=${cameraHelper.controllers.length}, '
          'lastInit=${cameraHelper.controllers.last.isInitialized}, '
          'lastDisposed=${cameraHelper.controllers.last.disposed}',
    );
  });
}
