import 'dart:typed_data';

import 'package:app/app.dart';
import 'package:app/ui/camera_home/bloc/camera_home_bloc.dart';
import 'package:app/ui/camera_home/bloc/camera_home_event.dart';
import 'package:app/ui/camera_home/bloc/camera_home_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockCameraHomeBloc extends MockBloc<CameraHomeEvent, CameraHomeState>
    implements CameraHomeBloc {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAppBloc extends MockBloc<AppEvent, AppState> implements AppBloc {}

class _MockCommonBloc extends MockBloc<CommonEvent, CommonState> implements CommonBloc {}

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

  Widget wrapWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: child,
      ),
    );
  }

  testWidgets('cameraIdle displays sample viewfinder, feed button, and draft resume',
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

    await tester.pumpWidget(wrapWidget(const CameraHomePage()));
    await tester.pump();

    expect(find.text('Cà phê sáng'), findsOneWidget);
    expect(find.text('Xem khoảnh khắc'), findsOneWidget);
    expect(find.textContaining('Tiếp tục ảnh nháp'), findsOneWidget);
  });

  testWidgets('capturePreview renders quick composer and dispatches publish',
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

    await tester.pumpWidget(wrapWidget(const CameraHomePage()));
    await tester.pump();

    expect(find.text('Chỉ mình tôi'), findsOneWidget);
    expect(find.text('Tất cả bạn bè'), findsOneWidget);
    expect(find.text('Giữ nháp và để sau'), findsOneWidget);

    await tester.tap(find.text('Giữ nháp và để sau'));
    verify(() => bloc.add(const CameraDraftKeptPressed())).called(1);
  });

  testWidgets('feed mode renders 3D helix controls and own vs friend bottom bars',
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

    await tester.pumpWidget(wrapWidget(const CameraHomePage()));
    await tester.pump();

    expect(find.text('Trục X'), findsOneWidget);
    expect(find.text('Trục Y'), findsOneWidget);
    expect(find.text('Gửi lời nhắn…'), findsOneWidget);

    await tester.tap(find.text('Trục Y'));
    verify(() => bloc.add(const FeedAxisChanged(axis: SpringAxis.y))).called(1);
  });
}
