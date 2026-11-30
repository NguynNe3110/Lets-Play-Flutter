import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/app.dart';
import 'package:app/common_view/floating_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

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
    for (final bottomInset in [0.0, 34.0]) {
      testWidgets('$trigger stays above the navigation with inset $bottomInset',
          (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        tester.view.padding = FakeViewPadding(bottom: bottomInset);
        tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(
          rootNavigatorKey: GlobalKey<NavigatorState>(),
          tabNavigatorKey: GlobalKey<NavigatorState>(),
          onNavTap: () {},
        ));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(trigger));
        await tester.pumpAndSettle();

        expect(find.byType(SnackBar), findsOneWidget);
        final snackbar = tester.getRect(find.byType(SnackBar));
        final navigation = tester.getRect(find.byKey(_navKey));
        expect(snackbar.bottom, lessThanOrEqualTo(navigation.top));
        expect(tester.takeException(), isNull);
        final previewName = trigger == _showToastKey ? 'toast' : 'snackbar';
        await _capturePreview(tester, '${previewName}_$bottomInset');
      });
    }
  }
}
