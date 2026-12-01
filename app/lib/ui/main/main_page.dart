import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  void initState() {
    super.initState();
    bloc.add(const MainPageInitiated(id: 0));
  }

  @override
  Widget buildPage(BuildContext context) {
    final appNavigator = navigator as AppNavigatorImpl;
    final colors = AppColors.of(context);
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AutoTabsRouter(
      routes: appNavigator.tabRoutes,
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        appNavigator.tabsRouter = tabsRouter;

        return Scaffold(
          backgroundColor: colors.backgroundColor,
          resizeToAvoidBottomInset: false,
          body: Stack(
            fit: StackFit.expand,
            children: [
              child,
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: BlocBuilder<MainBloc, MainState>(
                  buildWhen: (previous, current) =>
                      previous.isBottomNavVisible != current.isBottomNavVisible ||
                      previous.unreadMessagesCount != current.unreadMessagesCount,
                  builder: (context, state) {
                    if (!state.isBottomNavVisible || isKeyboardOpen) {
                      return const SizedBox.shrink();
                    }

                    return FloatingBottomNav(
                      items: [
                        const KeoNavItemData(
                          label: 'Home',
                          icon: KeoIconType.home,
                        ),
                        const KeoNavItemData(
                          label: 'Kèo',
                          icon: KeoIconType.rooms,
                        ),
                        KeoNavItemData(
                          label: 'Tin nhắn',
                          icon: KeoIconType.chat,
                          badgeCount: state.unreadMessagesCount,
                        ),
                        const KeoNavItemData(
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
