import 'package:app/app.dart';
import 'package:app/ui/camera_home/bloc/camera_home_bloc.dart';
import 'package:app/ui/camera_home/bloc/camera_home_state.dart';
import 'package:app/ui/camera_home/widgets/camera_home_sheets.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockCameraHomeBloc extends Mock implements CameraHomeBloc {}

class _MockCameraHomeState extends Mock implements CameraHomeState {}

class _MockPhotoPlacement extends Mock implements PhotoPlacement {}

void main() {
  for (final managePhoto in [false, true]) {
    testWidgets('${managePhoto ? 'manage photo' : 'author filter'} closes only the root sheet',
        (tester) async {
      final rootKey = GlobalKey<NavigatorState>();
      final tabKey = GlobalKey<NavigatorState>();
      final bloc = _MockCameraHomeBloc();
      final state = _MockCameraHomeState();
      final placement = _MockPhotoPlacement();
      when(() => bloc.state).thenReturn(state);
      when(() => state.feed).thenReturn(const []);
      when(() => state.myRooms).thenReturn(const []);
      when(() => state.authorFilterId).thenReturn(null);
      when(() => placement.placementId).thenReturn('placement-1');

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(
            DeviceConstants.designDeviceWidth,
            DeviceConstants.designDeviceHeight,
          ),
          builder: (context, _) => MaterialApp(
            navigatorKey: rootKey,
            theme: lightTheme,
            home: Builder(
              builder: (context) {
                AppDimen.of(context);
                AppColors.of(context);
                return Scaffold(
                  extendBody: true,
                  bottomNavigationBar: const SizedBox(height: 80),
                  body: Navigator(
                    key: tabKey,
                    onGenerateInitialRoutes: (_, __) => [
                      MaterialPageRoute<void>(
                        builder: (_) => const Scaffold(body: Text('Tab root')),
                      ),
                      MaterialPageRoute<void>(
                        builder: (tabContext) => Scaffold(
                          body: Center(
                            child: TextButton(
                              onPressed: () {
                                if (managePhoto) {
                                  showManagePhotoSheet(
                                    context: tabContext,
                                    bloc: bloc,
                                    placement: placement,
                                  );
                                } else {
                                  showAuthorFilterSheet(context: tabContext, bloc: bloc);
                                }
                              },
                              child: const Text('Open sheet'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(rootKey.currentState!.canPop(), isTrue);
      expect(tabKey.currentState!.canPop(), isTrue);

      await tester.tap(find.text(managePhoto ? 'Gỡ khỏi vị trí hiện tại' : 'Mọi người'));
      await tester.pumpAndSettle();

      expect(find.byType(KeoBottomSheet), findsNothing);
      expect(rootKey.currentState!.canPop(), isFalse);
      expect(tabKey.currentState!.canPop(), isTrue);
      expect(find.text('Open sheet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
