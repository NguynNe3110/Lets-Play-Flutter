import 'dart:async';
import 'dart:ui' as ui;

import 'package:app/app.dart';
import 'package:app/ui/camera_home/bloc/camera_home_bloc.dart';
import 'package:app/ui/camera_home/bloc/camera_home_event.dart';
import 'package:app/ui/camera_home/bloc/camera_home_state.dart';
import 'package:app/ui/camera_home/camera_device_helper.dart';
import 'package:app/ui/camera_home/widgets/camera_home_sheets.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:camera/camera.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockCameraHomeBloc extends MockBloc<CameraHomeEvent, CameraHomeState>
    implements CameraHomeBloc {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAppBloc extends MockBloc<AppEvent, AppState> implements AppBloc {}

class _MockCommonBloc extends MockBloc<CommonEvent, CommonState> implements CommonBloc {}

class _FakeCameraControllerHandle implements CameraControllerHandle {
  _FakeCameraControllerHandle({this.initCompleter});

  final Completer<void>? initCompleter;
  bool _initialized = false;
  bool disposed = false;
  FlashMode _flashMode = FlashMode.auto;
  final List<FlashMode> setFlashCalls = [];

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
    setFlashCalls.add(mode);
  }

  @override
  Future<Uint8List> takePictureBytes() async => _samplePngBytes;

  @override
  Widget buildPreview() => const ColoredBox(
        key: Key('fake-camera-preview'),
        color: Colors.black,
      );

  @override
  Future<void> dispose() async {
    disposed = true;
    _initialized = false;
  }
}

class _FakeCameraDeviceHelper extends CameraDeviceHelper {
  _FakeCameraDeviceHelper();

  Completer<void>? nextInitCompleter;
  final List<_FakeCameraControllerHandle> createdControllers = [];

  int get activeControllerCount =>
      createdControllers.where((c) => c.isInitialized && !c.disposed).length;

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
    final handle = _FakeCameraControllerHandle(initCompleter: nextInitCompleter);
    nextInitCompleter = null;
    createdControllers.add(handle);
    return handle;
  }
}

class _FakeTabsRouter extends ChangeNotifier implements TabsRouter {
  _FakeTabsRouter({int initialIndex = 0}) : _activeIndex = initialIndex;

  int _activeIndex;

  @override
  int get activeIndex => _activeIndex;

  @override
  void setActiveIndex(int index, {bool notify = true}) {
    if (_activeIndex == index) {
      return;
    }
    _activeIndex = index;
    if (notify) {
      notifyListeners();
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Minimal valid 1x1 transparent PNG.
final _samplePngBytes = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

void main() {
  late _MockCameraHomeBloc bloc;
  late _MockAppNavigator navigator;
  late _MockAppBloc appBloc;
  late _MockCommonBloc commonBloc;

  setUpAll(() {
    registerFallbackValue(const CameraHomeInitiated());
  });

  setUp(() async {
    await GetIt.instance.reset();
    bloc = _MockCameraHomeBloc();
    navigator = _MockAppNavigator();
    appBloc = _MockAppBloc();
    commonBloc = _MockCommonBloc();

    when(() => appBloc.state).thenReturn(const AppState());
    when(() => commonBloc.state).thenReturn(const CommonState());

    GetIt.instance.registerFactory<CameraHomeBloc>(() => bloc);
    GetIt.instance.registerSingleton<AppNavigator>(navigator);
    GetIt.instance.registerSingleton<AppBloc>(appBloc);
    GetIt.instance.registerSingleton<CommonBloc>(commonBloc);
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Widget wrapWidget(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 844),
    bool dark = false,
    double textScale = 1,
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: dark ? darkTheme : lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: child,
      ),
    );
  }

  testWidgets('cameraIdle keeps stationary layout, centered friends pill, and swipes left to feed',
      (tester) async {
    when(() => bloc.state).thenReturn(
      CameraHomeState(
        viewMode: CameraHomeViewMode.cameraIdle,
        draft: CaptureDraftState(
          bytes: _samplePngBytes,
          fileName: 'draft.png',
          caption: 'Nháp sáng nay',
        ),
      ),
    );

    await tester.pumpWidget(wrapWidget(tester, const CameraHomePage()));
    await tester.pump();

    expect(find.byType(KeoAppHeader), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(KeoAppHeader),
        matching: find.byType(KeoFriendsPill),
      ),
      findsOneWidget,
    );
    expect(find.text('0 bạn bè · Kết bạn'), findsOneWidget);
    expect(find.byTooltip('Tải ảnh xuống'), findsNothing);
    expect(tester.getSize(find.byKey(const ValueKey('camera-photo-stage'))).width, 390);
    expect(find.text('Keo'), findsNothing);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Dùng camera'), findsNothing);
    expect(find.text('Thư viện'), findsNothing);
    expect(find.text('Đổi cảnh'), findsNothing);
    expect(find.text('Xem khoảnh khắc'), findsNothing);
    expect(find.text('Cà phê sáng'), findsOneWidget);
    expect(find.textContaining('Tiếp tục ảnh nháp'), findsOneWidget);

    await tester.drag(find.byType(CameraHomePage), const Offset(-180, 0));
    verify(
      () => bloc.add(const CameraHomeViewModeChanged(mode: CameraHomeViewMode.feed)),
    ).called(1);
  });

  testWidgets('capturePreview stays inline on Home with tap-on-photo caption entry',
      (tester) async {
    when(() => bloc.state).thenReturn(
      CameraHomeState(
        viewMode: CameraHomeViewMode.capturePreview,
        draft: CaptureDraftState(
          bytes: _samplePngBytes,
          fileName: 'shot.png',
        ),
      ),
    );

    await tester.pumpWidget(wrapWidget(tester, const CameraHomePage()));
    await tester.pump();

    expect(find.byType(KeoAppHeader), findsOneWidget);
    expect(find.text('Gửi đến...'), findsOneWidget);
    expect(find.byType(KeoFriendsPill), findsNothing);
    expect(find.byTooltip('Thông báo'), findsNothing);
    expect(find.byTooltip('Tải ảnh xuống'), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('camera-photo-stage'))).width, 390);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Thêm tiêu đề…'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Thêm tiêu đề…'));
    await tester.pump();

    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Chiều mưa');
    verify(() => bloc.add(const CameraDraftCaptionChanged(caption: 'Chiều mưa'))).called(1);

    await tester.tap(find.byTooltip('Chụp lại'));
    verify(() => bloc.add(const CameraDraftRetakePressed())).called(1);

    await tester.tap(find.bySemanticsLabel('Gửi ảnh'));
    verify(() => bloc.add(const CameraMomentPublished())).called(1);
  });

  testWidgets('recipients start at All, with room albums left and friends right',
      (tester) async {
    when(() => bloc.state).thenReturn(
      CameraHomeState(
        viewMode: CameraHomeViewMode.capturePreview,
        draft: CaptureDraftState(bytes: _samplePngBytes, fileName: 'shot.png'),
        myRooms: const [
          MyRoom(roomId: 'room-1', name: 'Đà Lạt'),
          MyRoom(roomId: 'room-2', name: 'Vũng Tàu'),
        ],
        friends: const [
          Friend(accountId: 'friend-1', displayName: 'Linh'),
          Friend(accountId: 'friend-2', displayName: 'Minh'),
          Friend(accountId: 'friend-3', displayName: 'An'),
          Friend(accountId: 'friend-4', displayName: 'Bình'),
          Friend(accountId: 'friend-5', displayName: 'Mai'),
        ],
      ),
    );

    await tester.pumpWidget(wrapWidget(tester, const CameraHomePage()));
    await tester.pump();

    final all = find.byKey(const ValueKey('recipient-all-friends'));
    final room = find.byKey(const ValueKey('recipient-room-room-1'));
    final friend = find.byKey(const ValueKey('recipient-friend-friend-1'));
    expect(tester.getCenter(all).dx, closeTo(195, 1));
    expect(tester.getCenter(room).dx, lessThan(tester.getCenter(all).dx));
    expect(tester.getCenter(friend).dx, greaterThan(tester.getCenter(all).dx));

    // Default draft selects "Tất cả" and leaves room albums unselected.
    expect(tester.getSemantics(all).flagsCollection.isSelected, ui.Tristate.isTrue);
    expect(tester.getSemantics(room).flagsCollection.isSelected, ui.Tristate.isFalse);

    // Room album uses terracotta/orange styling distinct from friends' green styling.
    final roomLabel = tester.widget<Text>(
      find.descendant(of: room, matching: find.text('Đà Lạt')),
    );
    final allLabel = tester.widget<Text>(
      find.descendant(of: all, matching: find.text('Tất cả')),
    );
    expect(roomLabel.style?.color, AppColors.defaultAppColor.onPeachColor);
    expect(allLabel.style?.color, AppColors.defaultAppColor.primaryColor);

    await tester.tap(all);
    await tester.tap(room);
    await tester.tap(friend);
    verify(() => bloc.add(const CameraDraftAllFriendsToggled())).called(1);
    verify(() => bloc.add(const CameraDraftRoomToggled(roomId: 'room-1'))).called(1);
    verify(
      () => bloc.add(const CameraDraftQuickFriendToggled(friendAccountId: 'friend-1')),
    ).called(1);

    final strip = find.byKey(const ValueKey('capture-recipient-list'));
    await tester.drag(strip, const Offset(-400, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('recipient-friend-friend-5')));
    verify(
      () => bloc.add(const CameraDraftQuickFriendToggled(friendAccountId: 'friend-5')),
    ).called(1);

    await tester.drag(strip, const Offset(1000, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('recipient-room-room-2')));
    verify(() => bloc.add(const CameraDraftRoomToggled(roomId: 'room-2'))).called(1);
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 640),
    const Size(390, 640),
    const Size(430, 932),
    const Size(600, 960),
  ]) {
    testWidgets('preview fills width at $size with larger text in dark theme', (tester) async {
      when(() => bloc.state).thenReturn(
        CameraHomeState(
          viewMode: CameraHomeViewMode.capturePreview,
          draft: CaptureDraftState(bytes: _samplePngBytes, fileName: 'shot.png'),
          myRooms: const [MyRoom(roomId: 'room-1', name: 'Phòng có tên rất dài')],
          friends: const [Friend(accountId: 'friend-1', displayName: 'Người bạn có tên dài')],
        ),
      );

      await tester.pumpWidget(
        wrapWidget(tester, const CameraHomePage(), size: size, dark: true, textScale: 1.3),
      );
      await tester.pump();

      expect(tester.getSize(find.byKey(const ValueKey('camera-photo-stage'))).width, size.width);
      expect(find.bySemanticsLabel('Gửi ảnh'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('caption keyboard keeps the photo full width without overflowing', (tester) async {
    when(() => bloc.state).thenReturn(
      CameraHomeState(
        viewMode: CameraHomeViewMode.capturePreview,
        draft: CaptureDraftState(bytes: _samplePngBytes, fileName: 'shot.png'),
      ),
    );
    await tester.pumpWidget(
      wrapWidget(tester, const CameraHomePage(), size: const Size(320, 640)),
    );
    await tester.pump();
    await tester.tap(find.text('Thêm tiêu đề…'));
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();

    expect(tester.getSize(find.byKey(const ValueKey('camera-photo-stage'))).width, 320);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('download saves draft bytes without publishing or discarding the draft',
      (tester) async {
    final calls = <MethodCall>[];
    const channel = MethodChannel('gal');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);

      return call.method == 'hasAccess' || call.method == 'requestAccess' ? true : null;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    when(() => bloc.state).thenReturn(
      CameraHomeState(
        viewMode: CameraHomeViewMode.capturePreview,
        draft: CaptureDraftState(bytes: _samplePngBytes, fileName: 'shot.png'),
      ),
    );

    await tester.pumpWidget(wrapWidget(tester, const CameraHomePage()));
    await tester.pump();
    await tester.tap(find.byTooltip('Tải ảnh xuống'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final saved = calls.singleWhere((call) => call.method == 'putImageBytes');
    expect(saved.arguments['bytes'], _samplePngBytes);
    expect(saved.arguments['name'], 'shot');
    expect(find.text('Đã lưu ảnh vào thư viện'), findsOneWidget);
    expect(find.text('Gửi đến...'), findsOneWidget);
    verifyNever(() => bloc.add(const CameraMomentPublished()));
    verifyNever(() => bloc.add(const CameraDraftRetakePressed()));
  });

  testWidgets('download permission denial keeps the draft available for retry', (tester) async {
    const channel = MethodChannel('gal');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
      throw PlatformException(code: 'ACCESS_DENIED');
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    when(() => bloc.state).thenReturn(
      CameraHomeState(
        viewMode: CameraHomeViewMode.capturePreview,
        draft: CaptureDraftState(bytes: _samplePngBytes, fileName: 'shot.png'),
      ),
    );

    await tester.pumpWidget(wrapWidget(tester, const CameraHomePage()));
    await tester.pump();
    await tester.tap(find.byTooltip('Tải ảnh xuống'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('Chưa có quyền lưu ảnh.'), findsOneWidget);
    expect(find.byTooltip('Tải ảnh xuống'), findsOneWidget);
    expect(find.text('Thêm tiêu đề…'), findsOneWidget);
    verifyNever(() => bloc.add(const CameraDraftRetakePressed()));
  });

  testWidgets('feed mode renders header controls, 3D axis switch, and swipes right back to Home',
      (tester) async {
    const account = Account(id: 'me-1', displayName: 'Tôi');
    const friendPhoto = PhotoPlacement(
      placementId: 'plc-friend',
      momentId: 'mom-friend',
      kind: PlacementKind.personal,
      author: SocialUser(id: 'u-2', displayName: 'Linh'),
      caption: 'Trà chiều',
    );
    const ownPhoto = PhotoPlacement(
      placementId: 'plc-me',
      momentId: 'mom-me',
      kind: PlacementKind.personal,
      author: SocialUser(id: 'me-1', displayName: 'Tôi'),
      reactionCount: 2,
    );

    when(() => bloc.state).thenReturn(
      const CameraHomeState(
        viewMode: CameraHomeViewMode.feed,
        account: account,
        feed: [friendPhoto, ownPhoto],
        feedIndex: 0,
      ),
    );

    await tester.pumpWidget(wrapWidget(tester, const CameraHomePage()));
    await tester.pump();

    expect(find.byTooltip('Về chụp ảnh'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(KeoAppHeader),
        matching: find.byType(KeoFriendsPill),
      ),
      findsOneWidget,
    );
    expect(find.text('Trục X'), findsOneWidget);
    expect(find.text('Trục Y'), findsOneWidget);
    expect(find.text('Gửi lời nhắn…'), findsOneWidget);

    await tester.tap(find.text('Trục Y'));
    verify(() => bloc.add(const FeedAxisChanged(axis: SpringAxis.y))).called(1);

    await tester.drag(find.text('Trà chiều'), const Offset(180, 0));
    verify(
      () => bloc.add(const CameraHomeViewModeChanged(mode: CameraHomeViewMode.cameraIdle)),
    ).called(1);
  });

  testWidgets(
      'camera initializes with FlashMode.off, keeps stage rect steady on capture, releases on preview/tab switch, and blocks stale init',
      (tester) async {
    final stateController = StreamController<CameraHomeState>.broadcast();
    addTearDown(stateController.close);
    var currentState = const CameraHomeState(viewMode: CameraHomeViewMode.cameraIdle);
    when(() => bloc.state).thenAnswer((_) => currentState);
    whenListen(bloc, stateController.stream, initialState: currentState);

    void setStateAndEmit(CameraHomeState next) {
      currentState = next;
      stateController.add(next);
    }

    when(() => bloc.add(any())).thenAnswer((invocation) {
      final event = invocation.positionalArguments.first as CameraHomeEvent;
      if (event is CameraDraftCaptured) {
        setStateAndEmit(
          currentState.copyWith(
            viewMode: CameraHomeViewMode.capturePreview,
            draft: CaptureDraftState(
              bytes: event.bytes,
              fileName: event.fileName,
              caption: 'Giữ nháp',
            ),
          ),
        );
      } else if (event is CameraDraftRetakePressed) {
        setStateAndEmit(
          currentState.copyWith(
            viewMode: CameraHomeViewMode.cameraIdle,
            draft: null,
          ),
        );
      }
    });

    final helper = _FakeCameraDeviceHelper();
    final tabsRouter = _FakeTabsRouter(initialIndex: 0);
    addTearDown(tabsRouter.dispose);

    await tester.pumpWidget(
      wrapWidget(
        tester,
        TabsRouterScope(
          controller: tabsRouter,
          stateHash: 0,
          child: CameraHomePage(deviceHelper: helper),
        ),
        size: const Size(390, 640),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(helper.createdControllers.length, 1);
    expect(helper.activeControllerCount, 1);
    expect(helper.createdControllers.first.setFlashCalls, [FlashMode.off]);
    expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);

    final idleStageRect = tester.getRect(find.byKey(const ValueKey('camera-photo-stage')));

    // Capture photo -> preview keeps exact same stage rect and disposes camera after frame.
    await tester.tap(find.bySemanticsLabel('Chụp ảnh'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(Image), findsOneWidget);
    final previewStageRect = tester.getRect(find.byKey(const ValueKey('camera-photo-stage')));
    expect(previewStageRect, idleStageRect);
    expect(helper.activeControllerCount, 0);
    expect(helper.createdControllers.first.disposed, isTrue);

    // Switch tab away and back while previewing -> keeps draft & caption, camera remains off.
    tabsRouter.setActiveIndex(1);
    await tester.pump();
    tabsRouter.setActiveIndex(0);
    await tester.pump();
    expect(find.text('Giữ nháp'), findsOneWidget);
    expect(helper.activeControllerCount, 0);

    // Retake -> re-activates camera on Home tab.
    await tester.tap(find.byTooltip('Chụp lại'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(helper.createdControllers.length, 2);
    expect(helper.activeControllerCount, 1);

    // App backgrounded -> releases camera; resumed -> re-activates only when on Home cameraIdle.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(helper.activeControllerCount, 0);

    // Race condition: start pending init on resume, switch tab before init finishes -> stale controller disposed.
    final pendingInit = Completer<void>();
    helper.nextInitCompleter = pendingInit;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    tabsRouter.setActiveIndex(1);
    await tester.pump();
    pendingInit.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(helper.activeControllerCount, 0);
    expect(helper.createdControllers.last.disposed, isTrue);
  });

  testWidgets('showFriendsAndRequestsSheet copies account code, updates live via Bloc, and handles guest login CTA',
      (tester) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    final stateController = StreamController<CameraHomeState>.broadcast();
    addTearDown(stateController.close);
    var currentState = const CameraHomeState(
      isAuthenticated: true,
      account: Account(id: 'acc-A-1234', displayName: 'Minh Anh'),
    );
    when(() => bloc.state).thenAnswer((_) => currentState);
    whenListen(bloc, stateController.stream, initialState: currentState);

    await tester.pumpWidget(
      wrapWidget(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showFriendsAndRequestsSheet(
                  context: context,
                  bloc: bloc,
                ),
                child: const Text('Mở bạn bè'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Mở bạn bè'));
    await tester.pumpAndSettle();

    expect(find.text('Mã kết bạn của bạn'), findsOneWidget);
    expect(find.text('acc-A-1234'), findsOneWidget);

    await tester.tap(find.byKey(const Key('copy-friend-code-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(copiedText, 'acc-A-1234');
    expect(find.text('Đã sao chép mã kết bạn.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('friend-code-input')), 'acc-B-5678');
    await tester.tap(find.byKey(const Key('send-friend-request-button')));
    verify(() => bloc.add(const FriendRequestSent(targetAccountId: 'acc-B-5678'))).called(1);

    // Emit live update while sheet is open -> outgoing and friend appear immediately.
    currentState = currentState.copyWith(
      friendRequestSuccessMessage: 'Đã gửi lời mời kết bạn!',
      friendRequests: const FriendRequests(
        outgoing: [
          FriendRequest(
            id: 'req-1',
            receiverAccountId: 'acc-B-5678',
            receiverDisplayName: 'Tuấn',
          ),
        ],
      ),
      friends: const [
        Friend(accountId: 'acc-C-9999', displayName: 'Lan'),
      ],
    );
    stateController.add(currentState);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Đã gửi lời mời kết bạn!'), findsOneWidget);
    expect(find.text('Lời mời đã gửi (1)'), findsOneWidget);
    expect(find.text('Tuấn'), findsOneWidget);
    expect(find.text('Bạn bè (1)'), findsOneWidget);
    expect(find.text('Lan'), findsOneWidget);

    // Dismiss top banner timer cleanly before test ends.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Unauthenticated state without account shows login CTA.
    when(() => navigator.push(const AppRouteInfo.login())).thenAnswer((_) async => null);
    currentState = const CameraHomeState(isAuthenticated: false, account: null);
    when(() => bloc.state).thenReturn(currentState);
    stateController.add(currentState);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('friend-code-login-button')));
    await tester.pumpAndSettle();
    verify(() => navigator.push(const AppRouteInfo.login())).called(1);
  });
}
