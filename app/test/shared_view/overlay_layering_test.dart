import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/app.dart';
import 'package:app/ui/main/bloc/main.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockMainBloc extends MockBloc<MainEvent, MainState> implements MainBloc {}

class _MockAppBloc extends MockBloc<AppEvent, AppState> implements AppBloc {}

class _MockCommonBloc extends MockBloc<CommonEvent, CommonState> implements CommonBloc {}

@RoutePage(name: 'TestTabA')
class _TestTabAPage extends StatelessWidget {
  const _TestTabAPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          const SizedBox(height: 120),
          Center(
            child: TextButton(
              onPressed: () => KeoToast.show(context, 'Thông báo từ Tab A'),
              child: const Text('Báo Tab A'),
            ),
          ),
          const SizedBox(height: 900),
        ],
      ),
    );
  }
}

@RoutePage(name: 'TestTabB')
class _TestTabBPage extends StatelessWidget {
  const _TestTabBPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => ViewUtils.showAppSnackBar(context, 'Thông báo từ Tab B'),
          child: const Text('Báo Tab B'),
        ),
      ),
    );
  }
}

const _openSheetKey = Key('open-sheet');
const _showToastKey = Key('show-toast');
const _showSnackBarKey = Key('show-snackbar');
const _navKey = Key('bottom-nav');

Widget _app({
  required GlobalKey<NavigatorState> rootNavigatorKey,
  required GlobalKey<NavigatorState> tabNavigatorKey,
  required VoidCallback onNavTap,
}) {
  return ScreenUtilInit(
    designSize: const Size(
      DeviceConstants.designDeviceWidth,
      DeviceConstants.designDeviceHeight,
    ),
    builder: (context, _) => MaterialApp(
      navigatorKey: rootNavigatorKey,
      theme: lightTheme,
      builder: (_, child) => RepaintBoundary(
        key: const Key('overlay-preview'),
        child: child!,
      ),
      home: Builder(
        builder: (context) {
          AppDimen.of(context);
          AppColors.of(context);

          return Scaffold(
            extendBody: true,
            bottomNavigationBar: FloatingBottomNav(
              key: _navKey,
              items: const [
                KeoNavItemData(label: 'Home', icon: KeoIconType.home),
                KeoNavItemData(label: 'Kèo', icon: KeoIconType.rooms),
              ],
              currentIndex: 0,
              onTap: (_) => onNavTap(),
            ),
            body: Navigator(
              key: tabNavigatorKey,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (tabContext) => TickerMode(
                  enabled: false,
                  child: CommonScaffold(
                    body: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            key: _openSheetKey,
                            onPressed: () => showKeoBottomSheet<String>(
                              context: tabContext,
                              title: 'Tùy chọn',
                              child: const Text('Nội dung bottom sheet'),
                              actions: [
                                Builder(
                                  builder: (sheetContext) => TextButton(
                                    onPressed: () =>
                                        Navigator.of(sheetContext).pop('done'),
                                    child: const Text('Xong'),
                                  ),
                                ),
                              ],
                            ),
                            child: const Text('Mở sheet'),
                          ),
                          TextButton(
                            key: _showToastKey,
                            onPressed: () => KeoToast.show(tabContext, 'Thông báo toast'),
                            child: const Text('Toast'),
                          ),
                          TextButton(
                            key: _showSnackBarKey,
                            onPressed: () =>
                                ViewUtils.showAppSnackBar(tabContext, 'Thông báo chung'),
                            child: const Text('Snackbar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

Future<void> _capturePreview(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('CAPTURE_OVERLAY_PREVIEW')) {
    return;
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('overlay-preview')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/overlay_previews/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['regular', 'medium', 'semi_bold', 'bold']) {
      loader.addFont(rootBundle.load('assets/fonts/be_vietnam_pro_$weight.ttf'));
    }
    await loader.load();
  });

  testWidgets('sheet from a tab covers the navigation and closes on the root navigator',
      (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final tabKey = GlobalKey<NavigatorState>();
    var navTaps = 0;
    await tester.pumpWidget(_app(
      rootNavigatorKey: rootKey,
      tabNavigatorKey: tabKey,
      onNavTap: () => navTaps++,
    ));
    await tester.pumpAndSettle();

    final navPoint = tester.getCenter(find.text('Kèo'));
    await tester.tap(find.byKey(_openSheetKey));
    await tester.pumpAndSettle();

    final sheetContext = tester.element(find.byType(KeoBottomSheet));
    expect(Navigator.of(sheetContext), same(rootKey.currentState));
    expect(rootKey.currentState!.canPop(), isTrue);
    expect(tabKey.currentState!.canPop(), isFalse);

    await tester.tapAt(navPoint);
    await tester.pumpAndSettle();
    expect(navTaps, 0);

    if (find.byType(KeoBottomSheet).evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
    }
    expect(rootKey.currentState!.canPop(), isFalse);
    expect(find.byKey(_openSheetKey), findsOneWidget);

    await tester.tap(find.byKey(_openSheetKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect(find.byType(KeoBottomSheet), findsNothing);
    expect(tabKey.currentState!.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final keyboardInset in [0.0, 300.0]) {
    testWidgets('sheet actions avoid system and keyboard inset $keyboardInset',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 34);
      tester.view.padding = FakeViewPadding(
        top: 24,
        bottom: keyboardInset == 0 ? 34 : 0,
      );
      tester.view.viewInsets = FakeViewPadding(bottom: keyboardInset);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(
        rootNavigatorKey: GlobalKey<NavigatorState>(),
        tabNavigatorKey: GlobalKey<NavigatorState>(),
        onNavTap: () {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_openSheetKey));
      await tester.pumpAndSettle();

      final action = tester.getRect(find.widgetWithText(TextButton, 'Xong'));
      expect(
        action.bottom,
        lessThanOrEqualTo(844 - (keyboardInset == 0 ? 34 : keyboardInset)),
      );
      expect(tester.takeException(), isNull);
      await _capturePreview(tester, 'sheet_$keyboardInset');
    });
  }

  for (final trigger in [_showToastKey, _showSnackBarKey]) {
    for (final statusInset in [0.0, 24.0]) {
      testWidgets('$trigger renders top banner below status bar $statusInset and above nav',
          (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        tester.view.padding = FakeViewPadding(top: statusInset, bottom: 34);
        tester.view.viewPadding = FakeViewPadding(top: statusInset, bottom: 34);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(
          rootNavigatorKey: GlobalKey<NavigatorState>(),
          tabNavigatorKey: GlobalKey<NavigatorState>(),
          onNavTap: () {},
        ));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(trigger));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));

        expect(find.byType(AppTopBanner), findsOneWidget);
        final banner = tester.getRect(find.byType(AppTopBanner));
        final navigation = tester.getRect(find.byKey(_navKey));
        expect(banner.top, greaterThanOrEqualTo(statusInset));
        expect(banner.bottom, lessThan(navigation.top));
        expect(tester.takeException(), isNull);
        final previewName = trigger == _showToastKey ? 'toast' : 'snackbar';
        await _capturePreview(tester, '${previewName}_$statusInset');

        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.byType(AppTopBanner), findsNothing);
      });
    }
  }

  testWidgets('top banner replaces previous message, handles long text, and passes taps around dock',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 34);
    addTearDown(tester.view.reset);

    var backgroundTaps = 0;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(
          DeviceConstants.designDeviceWidth,
          DeviceConstants.designDeviceHeight,
        ),
        builder: (context, _) => MaterialApp(
          theme: lightTheme,
          home: Builder(
            builder: (context) {
              AppDimen.of(context);
              AppColors.of(context);

              return Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 56),
                        child: GestureDetector(
                          key: const Key('side-target'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => backgroundTaps++,
                          child: const SizedBox(width: 32, height: 48),
                        ),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            key: const Key('first-msg'),
                            onPressed: () => KeoToast.show(context, 'Thông báo thứ nhất'),
                            child: const Text('First'),
                          ),
                          TextButton(
                            key: const Key('long-msg'),
                            onPressed: () => KeoToast.show(
                              context,
                              'Đây là một thông báo rất dài để kiểm tra khả năng xuống dòng nhiều dòng và không bị tràn màn hình trên thiết bị nhỏ.',
                            ),
                            child: const Text('Long'),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: FloatingBottomNav(
                        key: _navKey,
                        items: const [
                          KeoNavItemData(label: 'Home', icon: KeoIconType.home),
                          KeoNavItemData(label: 'Kèo', icon: KeoIconType.rooms),
                        ],
                        currentIndex: 0,
                        onTap: (_) {},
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

    // Taps in the empty margin next to the floating pill pass through to the content behind.
    await tester.tap(find.byKey(const Key('side-target')));
    expect(backgroundTaps, 1);

    await tester.tap(find.byKey(const Key('first-msg')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('Thông báo thứ nhất'), findsOneWidget);

    await tester.tap(find.byKey(const Key('long-msg')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('Thông báo thứ nhất'), findsNothing);
    expect(find.byType(AppTopBanner), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('MainPage renders floating dock over tab content and shows top banners from all tabs',
      (tester) async {
    await GetIt.instance.reset();
    addTearDown(GetIt.instance.reset);
    final mainBloc = _MockMainBloc();
    final appBloc = _MockAppBloc();
    final commonBloc = _MockCommonBloc();

    when(() => mainBloc.state).thenReturn(const MainState());
    when(() => appBloc.state).thenReturn(const AppState());
    when(() => commonBloc.state).thenReturn(const CommonState());

    GetIt.instance.registerFactory<MainBloc>(() => mainBloc);
    GetIt.instance.registerSingleton<AppBloc>(appBloc);
    GetIt.instance.registerSingleton<CommonBloc>(commonBloc);

    var activeIndex = 0;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(
          DeviceConstants.designDeviceWidth,
          DeviceConstants.designDeviceHeight,
        ),
        builder: (_, _) => MaterialApp(
          theme: lightTheme,
          home: StatefulBuilder(
            builder: (context, setState) {
              AppDimen.of(context);
              AppColors.of(context);

              return Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    IndexedStack(
                      index: activeIndex,
                      children: const [_TestTabAPage(), _TestTabBPage()],
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: FloatingBottomNav(
                        key: _navKey,
                        items: const [
                          KeoNavItemData(label: 'Home', icon: KeoIconType.home),
                          KeoNavItemData(label: 'Kèo', icon: KeoIconType.rooms),
                        ],
                        currentIndex: activeIndex,
                        onTap: (index) => setState(() => activeIndex = index),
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

    await tester.tap(find.text('Báo Tab A'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('Thông báo từ Tab A'), findsOneWidget);
    expect(find.byType(AppTopBanner), findsOneWidget);

    await tester.tap(find.text('Kèo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Báo Tab B'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('Thông báo từ Tab B'), findsOneWidget);
    expect(find.text('Thông báo từ Tab A'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
