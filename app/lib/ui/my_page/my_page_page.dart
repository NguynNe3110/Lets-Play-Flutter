import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';

import '../../app.dart';
import 'bloc/my_page.dart';

@RoutePage(name: 'MyPageRoute')
class MyPagePage extends StatefulWidget {
  const MyPagePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _MyPagePageState();
  }
}

class _MyPagePageState extends BasePageState<MyPagePage, MyPageBloc> {
  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return CommonScaffold(
      appBar: CommonAppBar(
        text: S.current.myPage,
        leadingIcon: navigator.canPopSelfOrChildren ? LeadingIcon.back : LeadingIcon.none,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(Dimens.d20.responsive()),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BlocBuilder<AppBloc, AppState>(
                    buildWhen: (previous, current) =>
                        previous.isDarkTheme != current.isDarkTheme,
                    builder: (context, state) {
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              S.current.darkTheme,
                              style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                            ),
                          ),
                          Switch.adaptive(
                            value: state.isDarkTheme,
                            onChanged: (isDarkTheme) => appBloc.add(
                              AppThemeChanged(isDarkTheme: isDarkTheme),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: Dimens.d12.responsive()),
                  BlocBuilder<AppBloc, AppState>(
                    buildWhen: (previous, current) =>
                        previous.languageCode != current.languageCode,
                    builder: (context, state) {
                      return AppSegmentedControl<LanguageCode>(
                        items: const [
                          AppSegmentItem(value: LanguageCode.en, label: 'English'),
                          AppSegmentItem(value: LanguageCode.ja, label: '日本語'),
                        ],
                        selectedValue: state.languageCode,
                        onChanged: (code) => appBloc.add(
                          AppLanguageChanged(languageCode: code),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: Dimens.d16.responsive()),
            AppButton(
              label: 'Mở Cài đặt & Tài khoản đầy đủ',
              variant: AppButtonVariant.soft,
              isExpanded: true,
              onPressed: () => navigator.push(const AppRouteInfo.settings()),
            ),
            SizedBox(height: Dimens.d12.responsive()),
            AppButton(
              label: S.current.logout,
              leadingIcon: KeoIconType.logout,
              variant: AppButtonVariant.danger,
              isExpanded: true,
              onPressed: () => bloc.add(const LogoutButtonPressed()),
            ),
          ],
        ),
      ),
    );
  }
}
