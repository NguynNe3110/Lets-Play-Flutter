import 'package:app/app.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppRouter extends Mock implements AppRouter {}

class _MockTabsRouter extends Mock implements TabsRouter {}

class _MockStackRouter extends Mock implements StackRouter {}

class _MockPopupMapper extends Mock implements BasePopupInfoMapper {}

class _MockRouteMapper extends Mock implements BaseRouteInfoMapper {}

void main() {
  late _MockAppRouter rootRouter;
  late _MockStackRouter tabRouter;
  late AppNavigatorImpl navigator;

  setUp(() {
    rootRouter = _MockAppRouter();
    tabRouter = _MockStackRouter();
    final tabsRouter = _MockTabsRouter();
    when(() => tabsRouter.activeIndex).thenReturn(0);
    when(() => tabsRouter.stackRouterOfIndex(0)).thenReturn(tabRouter);
    when(() => rootRouter.maybePop<String>('done')).thenAnswer((_) async => true);
    when(() => tabRouter.maybePop<String>('done')).thenAnswer((_) async => true);
    navigator = AppNavigatorImpl(rootRouter, _MockPopupMapper(), _MockRouteMapper())
      ..tabsRouter = tabsRouter;
  });

  test('pop dismisses a root overlay before the current tab page', () async {
    when(() => rootRouter.hasPagelessTopRoute).thenReturn(true);

    expect(await navigator.pop<String>(result: 'done'), isTrue);

    verify(() => rootRouter.maybePop<String>('done')).called(1);
    verifyNever(() => tabRouter.maybePop<String>('done'));
  });

  test('pop keeps using the current tab when no root overlay is open', () async {
    when(() => rootRouter.hasPagelessTopRoute).thenReturn(false);

    expect(await navigator.pop<String>(result: 'done'), isTrue);

    verify(() => tabRouter.maybePop<String>('done')).called(1);
    verifyNever(() => rootRouter.maybePop<String>('done'));
  });

  test('an explicit root pop still uses the root router', () async {
    expect(await navigator.pop<String>(result: 'done', useRootNavigator: true), isTrue);

    verify(() => rootRouter.maybePop<String>('done')).called(1);
    verifyNever(() => tabRouter.maybePop<String>('done'));
  });
}
