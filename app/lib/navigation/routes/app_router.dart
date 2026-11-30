import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import '../../app.dart';

// ignore_for_file:prefer-single-widget-per-file
@AutoRouterConfig(
  replaceInRouteName: 'Page,Route',
)
@LazySingleton()
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.adaptive();

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: OnboardingRoute.page),
    AutoRoute(page: LoginRoute.page),

    AutoRoute(
      page: MainRoute.page,
      children: [
        AutoRoute(
          page: HomeTab.page,
          initial: true,
          maintainState: true,
          children: [
            AutoRoute(
              page: CameraHomeRoute.page,
              initial: true,
            ),
          ],
        ),
        AutoRoute(
          page: RoomsTab.page,
          maintainState: true,
          children: [
            AutoRoute(
              page: RoomsRoute.page,
              initial: true,
            ),
          ],
        ),
        AutoRoute(
          page: InboxTab.page,
          maintainState: true,
          children: [
            AutoRoute(
              page: InboxRoute.page,
              initial: true,
            ),
          ],
        ),
        AutoRoute(
          page: TimelineTab.page,
          maintainState: true,
          children: [
            AutoRoute(
              page: TimelineRoute.page,
              initial: true,
            ),
          ],
        ),
      ],
    ),

    AutoRoute(page: RoomPreviewRoute.page),
    AutoRoute(page: RoomDetailRoute.page),
    AutoRoute(page: ChatRoute.page),
    AutoRoute(page: NotificationsRoute.page),
    AutoRoute(page: SettingsRoute.page),

    AutoRoute(
      page: ItemDetailRoute.page,
      guards: [
        RouteGuard(GetIt.instance.get<IsLoggedInUseCase>()),
      ],
    ),
  ];
}

@RoutePage(name: 'HomeTab')
class HomeTabPage extends AutoRouter {
  const HomeTabPage({super.key});
}

@RoutePage(name: 'RoomsTab')
class RoomsTabPage extends AutoRouter {
  const RoomsTabPage({super.key});
}

@RoutePage(name: 'InboxTab')
class InboxTabPage extends AutoRouter {
  const InboxTabPage({super.key});
}

@RoutePage(name: 'TimelineTab')
class TimelineTabPage extends AutoRouter {
  const TimelineTabPage({super.key});
}
