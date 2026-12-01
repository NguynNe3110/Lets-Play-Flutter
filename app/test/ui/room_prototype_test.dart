import 'dart:async';

import 'package:app/app.dart';
import 'package:app/ui/room_detail/bloc/room_detail_bloc.dart';
import 'package:app/ui/room_detail/bloc/room_detail_event.dart';
import 'package:app/ui/room_detail/bloc/room_detail_state.dart';
import 'package:app/ui/room_detail/widgets/room_album_tab.dart';
import 'package:app/ui/room_detail/widgets/room_plan_tab.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _RoomBloc extends MockBloc<RoomDetailEvent, RoomDetailState> implements RoomDetailBloc {}

const _photos = [
  PhotoPlacement(
    placementId: 'p1',
    author: SocialUser(id: 'u1', displayName: 'An'),
  ),
  PhotoPlacement(
    placementId: 'p2',
    author: SocialUser(id: 'u2', displayName: 'Bình'),
  ),
];

const _initial = RoomDetailState(
  room: Room(name: 'Kèo cuối tuần'),
  album: RoomAlbum(effectiveWriteState: AlbumWriteState.open),
  albumPhotos: _photos,
  activePhotoPlacementId: 'p1',
  activePhotoComments: [PhotoComment(id: 'c1', text: 'Bình luận ảnh thứ nhất')],
);

Widget _wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(DeviceConstants.designDeviceWidth, DeviceConstants.designDeviceHeight),
  builder: (context, _) => MaterialApp(
    theme: lightTheme,
    home: Builder(
      builder: (context) {
        AppDimen.of(context);
        return Scaffold(body: SafeArea(child: child));
      },
    ),
  ),
);

void main() {
  late _RoomBloc bloc;
  setUp(() {
    bloc = _RoomBloc();
    when(() => bloc.state).thenReturn(_initial);
  });

  testWidgets('Album swipe requests the selected photo and hides previous comments', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final states = StreamController<RoomDetailState>();
    addTearDown(states.close);
    whenListen(bloc, states.stream, initialState: _initial);
    await tester.pumpWidget(
      _wrap(
        BlocBuilder<RoomDetailBloc, RoomDetailState>(
          bloc: bloc,
          builder: (_, state) => RoomAlbumTab(state: state, bloc: bloc),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bình luận ảnh thứ nhất'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-330, 0));
    await tester.pump(const Duration(milliseconds: 400));
    verify(() => bloc.add(const RoomPhotoCommentsRequested(placementId: 'p2'))).called(1);
    expect(find.text('Bình luận ảnh thứ nhất'), findsNothing);
    states.add(
      _initial.copyWith(
        activePhotoPlacementId: 'p2',
        activePhotoComments: const [PhotoComment(id: 'c2', text: 'Bình luận ảnh thứ hai')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bình luận ảnh thứ hai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Album switches grid/deck, keeps FABs visible and submits to selected photo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_wrap(RoomAlbumTab(state: _initial, bloc: bloc)));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNWidgets(2));
    await tester.tap(find.byTooltip('Xem lưới ảnh'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    await tester.tap(find.byType(PhotoTile).last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 1);
    final input = find.byType(AppTextField);
    await tester.ensureVisible(input);
    await tester.enterText(find.byType(TextField), 'Lời nhắn cho ảnh hai');
    await tester.tap(find.byTooltip('Gửi bình luận ảnh'));
    await tester.pump();
    verify(
      () => bloc.add(const RoomPhotoCommentAdded(placementId: 'p2', text: 'Lời nhắn cho ảnh hai')),
    ).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Timeline has no nested segmented tabs or camera action', (tester) async {
    await tester.pumpWidget(
      _wrap(
        SingleChildScrollView(
          child: RoomPlanTab(state: _initial, bloc: bloc),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lịch trình'), findsOneWidget);
    expect(find.text('Chưa chốt lịch'), findsOneWidget);
    expect(find.byType(AppSegmentedControl<RoomPlanSubTab>), findsNothing);
    expect(find.text('Chụp cho album'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
