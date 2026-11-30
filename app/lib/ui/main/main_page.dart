import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import '../../common_view/floating_bottom_nav.dart';

import '../../app.dart';
import 'bloc/main.dart';

@RoutePage()
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _MainPageState();
  }
}


class _MainPageState extends BasePageState<MainPage, MainBloc> {
  @override
  Widget buildPage(BuildContext context) {
    final appNavigator = navigator as AppNavigatorImpl;

    return AutoTabsScaffold(
      routes: appNavigator.tabRoutes,
      extendBody: true,
      bottomNavigationBuilder: (context, tabsRouter) {
        appNavigator.tabsRouter = tabsRouter;

        return FloatingBottomNav(
          items: const [
            KeoNavItemData(
              label: 'Home',
              icon: KeoIconType.home,
            ),
            KeoNavItemData(
              label: 'Kèo',
              icon: KeoIconType.rooms,
            ),
            KeoNavItemData(
              label: 'Tin nhắn',
              icon: KeoIconType.chat,
            ),
            KeoNavItemData(
              label: 'Thời gian',
              icon: KeoIconType.clock,
            ),
          ],
          currentIndex: tabsRouter.activeIndex,
          onTap: (index) {
            if (index == tabsRouter.activeIndex) {
              appNavigator.popUntilRootOfCurrentBottomTab();
              return;
            }

            tabsRouter.setActiveIndex(index);
          },
        );
      },
    );
  }
}
