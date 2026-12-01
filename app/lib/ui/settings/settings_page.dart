import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';

import '../../app.dart';
import 'bloc/settings_bloc.dart';
import 'bloc/settings_event.dart';
import 'bloc/settings_state.dart';

@RoutePage()
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends BasePageState<SettingsPage, SettingsBloc> {
  @override
  void initState() {
    super.initState();
    bloc.add(const SettingsInitiated());
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous.toastMessage != current.toastMessage && current.toastMessage.isNotEmpty,
      listener: (context, state) {
        KeoToast.show(context, state.toastMessage);
        bloc.add(const SettingsFeedbackCleared());
      },
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Cài đặt & tài khoản',
        leadingIcon: LeadingIcon.back,
      ),
      body: SafeArea(
        child: BlocBuilder<SettingsBloc, SettingsState>(
          buildWhen: (previous, current) =>
              previous.isLoading != current.isLoading ||
              previous.isSubmitting != current.isSubmitting ||
              previous.account != current.account ||
              previous.isLoggedIn != current.isLoggedIn ||
              previous.friends != current.friends ||
              previous.incomingRequests != current.incomingRequests ||
              previous.outgoingRequests != current.outgoingRequests ||
              previous.blockedUsers != current.blockedUsers,
          builder: (context, state) {
            final displayName =
                (state.account?.displayName.isNotEmpty ?? false)
                    ? state.account!.displayName
                    : (state.isLoggedIn ? 'Tài khoản của bạn' : 'Chế độ khách');
            final emailText = (state.account?.email.isNotEmpty ?? false)
                ? state.account!.email
                : 'Dữ liệu khách gắn theo phòng trên thiết bị này';

            return RefreshIndicator(
              onRefresh: () async {
                bloc.add(const SettingsRefreshed());
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  Dimens.d20.responsive(),
                  Dimens.d12.responsive(),
                  Dimens.d20.responsive(),
                  Dimens.d32.responsive(),
                ),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            AppAvatar(
                              name: displayName,
                              size: AppAvatarSize.large,
                              backgroundColor: colors.paleGreenColor,
                            ),
                            SizedBox(width: Dimens.d14.responsive()),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppPill(
                                    label: state.isLoggedIn ? 'Đã đăng nhập' : 'Chế độ khách',
                                    tone: state.isLoggedIn
                                        ? AppPillTone.green
                                        : AppPillTone.neutral,
                                  ),
                                  SizedBox(height: Dimens.d6.responsive()),
                                  Text(
                                    displayName,
                                    style: AppTextStyles.h2(color: colors.primaryTextColor),
                                  ),
                                  SizedBox(height: Dimens.d2.responsive()),
                                  Text(
                                    emailText,
                                    style: AppTextStyles.tiny(
                                      color: colors.secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (!state.isLoggedIn) ...[
                          SizedBox(height: Dimens.d14.responsive()),
                          AppButton(
                            label: S.current.login,
                            variant: AppButtonVariant.primary,
                            isExpanded: true,
                            onPressed: () => navigator.push(const AppRouteInfo.login()),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: Dimens.d12.responsive()),
                  FriendCodeCard(
                    account: state.account,
                    isAuthenticated: state.isLoggedIn,
                    onLoginPressed: () => navigator.push(const AppRouteInfo.login()),
                  ),
                  SizedBox(height: Dimens.d20.responsive()),
                  const AppSectionHeader(title: 'Giao diện & ngôn ngữ'),
                  SizedBox(height: Dimens.d10.responsive()),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BlocBuilder<AppBloc, AppState>(
                          buildWhen: (previous, current) =>
                              previous.isDarkTheme != current.isDarkTheme,
                          builder: (context, appState) {
                            return Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        S.current.darkTheme,
                                        style: AppTextStyles.subStrong(
                                          color: colors.primaryTextColor,
                                        ),
                                      ),
                                      SizedBox(height: Dimens.d2.responsive()),
                                      Text(
                                        'Chuyển bảng màu sáng / tối toàn ứng dụng',
                                        style: AppTextStyles.tiny(
                                          color: colors.secondaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: appState.isDarkTheme,
                                  onChanged: (isDarkTheme) => appBloc.add(
                                    AppThemeChanged(isDarkTheme: isDarkTheme),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: Dimens.d14.responsive()),
                        Divider(height: 1, color: colors.lineColor),
                        SizedBox(height: Dimens.d14.responsive()),
                        Text(
                          'Ngôn ngữ',
                          style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                        ),
                        SizedBox(height: Dimens.d10.responsive()),
                        BlocBuilder<AppBloc, AppState>(
                          buildWhen: (previous, current) =>
                              previous.languageCode != current.languageCode,
                          builder: (context, appState) {
                            return AppSegmentedControl<LanguageCode>(
                              items: const [
                                AppSegmentItem(
                                  value: LanguageCode.en,
                                  label: 'English',
                                ),
                                AppSegmentItem(
                                  value: LanguageCode.ja,
                                  label: '日本語',
                                ),
                              ],
                              selectedValue: appState.languageCode,
                              onChanged: (code) => appBloc.add(
                                AppLanguageChanged(languageCode: code),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Dimens.d20.responsive()),
                  AppSectionHeader(
                    title: 'Lời mời đang nhận (${state.incomingRequests.length})',
                  ),
                  SizedBox(height: Dimens.d10.responsive()),
                  if (state.incomingRequests.isEmpty)
                    const AppCard(child: Text('Chưa có lời mời mới.'))
                  else
                    AppCard(
                      padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
                      child: Column(
                        children: [
                          for (var i = 0; i < state.incomingRequests.length; i++)
                            AppListRow(
                              leading: AppAvatar(
                                name: state.incomingRequests[i].senderDisplayName,
                              ),
                              title: state.incomingRequests[i].senderDisplayName,
                              showDivider: i < state.incomingRequests.length - 1,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppButton(
                                    label: 'Từ chối',
                                    variant: AppButtonVariant.outline,
                                    size: AppButtonSize.small,
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => bloc.add(
                                              SettingsFriendRequestResponded(
                                                requestId:
                                                    state.incomingRequests[i].id,
                                                accept: false,
                                              ),
                                            ),
                                  ),
                                  SizedBox(width: Dimens.d6.responsive()),
                                  AppButton(
                                    label: 'Chấp nhận',
                                    variant: AppButtonVariant.soft,
                                    size: AppButtonSize.small,
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => bloc.add(
                                              SettingsFriendRequestResponded(
                                                requestId:
                                                    state.incomingRequests[i].id,
                                                accept: true,
                                              ),
                                            ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (state.outgoingRequests.isNotEmpty) ...[
                    SizedBox(height: Dimens.d20.responsive()),
                    AppSectionHeader(
                      title: 'Lời mời đã gửi (${state.outgoingRequests.length})',
                    ),
                    SizedBox(height: Dimens.d10.responsive()),
                    AppCard(
                      padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
                      child: Column(
                        children: [
                          for (var i = 0; i < state.outgoingRequests.length; i++)
                            AppListRow(
                              leading: AppAvatar(
                                name: state.outgoingRequests[i].receiverDisplayName.isEmpty
                                    ? 'U'
                                    : state.outgoingRequests[i].receiverDisplayName,
                              ),
                              title: state.outgoingRequests[i].receiverDisplayName.isEmpty
                                  ? state.outgoingRequests[i].receiverAccountId
                                  : state.outgoingRequests[i].receiverDisplayName,
                              subtitle: 'Đang chờ đồng ý',
                              showDivider: i < state.outgoingRequests.length - 1,
                              trailing: const AppPill(
                                label: 'Đã gửi',
                                tone: AppPillTone.neutral,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: Dimens.d20.responsive()),
                  AppSectionHeader(title: 'Bạn bè (${state.friends.length})'),
                  SizedBox(height: Dimens.d10.responsive()),
                  if (state.friends.isEmpty)
                    const AppCard(child: Text('Chưa có bạn bè nào.'))
                  else
                    AppCard(
                      padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
                      child: Column(
                        children: [
                          for (var i = 0; i < state.friends.length; i++)
                            AppListRow(
                              leading: AppAvatar(
                                name: state.friends[i].displayName,
                                imageUrl: state.friends[i].avatarUrl,
                              ),
                              title: state.friends[i].displayName,
                              subtitle: state.friends[i].email,
                              showDivider: i < state.friends.length - 1,
                              trailing: AppButton(
                                label: 'Chặn',
                                variant: AppButtonVariant.danger,
                                size: AppButtonSize.small,
                                onPressed: state.isSubmitting
                                    ? null
                                    : () => bloc.add(
                                          SettingsBlockToggled(
                                            userId: state.friends[i].accountId,
                                            block: true,
                                          ),
                                        ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (state.blockedUsers.isNotEmpty) ...[
                    SizedBox(height: Dimens.d20.responsive()),
                    AppSectionHeader(
                      title: 'Đã chặn (${state.blockedUsers.length})',
                    ),
                    SizedBox(height: Dimens.d10.responsive()),
                    AppCard(
                      padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
                      child: Column(
                        children: [
                          for (var i = 0; i < state.blockedUsers.length; i++)
                            AppListRow(
                              leading: AppAvatar(
                                name: state.blockedUsers[i].blockedDisplayName,
                              ),
                              title: state.blockedUsers[i].blockedDisplayName,
                              subtitle: 'Đang chặn',
                              showDivider: i < state.blockedUsers.length - 1,
                              trailing: AppButton(
                                label: 'Bỏ chặn',
                                variant: AppButtonVariant.outline,
                                size: AppButtonSize.small,
                                onPressed: state.isSubmitting
                                    ? null
                                    : () => bloc.add(
                                          SettingsBlockToggled(
                                            userId:
                                                state.blockedUsers[i].blockedAccountId,
                                            block: false,
                                          ),
                                        ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: Dimens.d16.responsive()),
                  const AppCallout(
                    message:
                        'Hủy kết bạn thu hồi phần chia sẻ cá nhân cũ. Ảnh nhóm xét quyền phòng riêng. Chặn còn ẩn nội dung hai chiều trong album chung; không xóa dữ liệu của người thứ ba.',
                    tone: AppCalloutTone.infoGreen,
                  ),
                  if (state.isLoggedIn) ...[
                    SizedBox(height: Dimens.d20.responsive()),
                    AppButton(
                      label: S.current.logout,
                      leadingIcon: KeoIconType.logout,
                      variant: AppButtonVariant.danger,
                      isExpanded: true,
                      onPressed: () => _confirmLogout(context),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showKeoBottomSheet<void>(
      context: context,
      title: S.current.logout,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppCallout(
            message: 'Phiên đăng nhập hiện tại trên thiết bị sẽ được xóa.',
            tone: AppCalloutTone.warningPeach,
          ),
          SizedBox(height: Dimens.d16.responsive()),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: S.current.cancel,
                  variant: AppButtonVariant.outline,
                  onPressed: () => Navigator.of(context, rootNavigator: true).maybePop(),
                ),
              ),
              SizedBox(width: Dimens.d8.responsive()),
              Expanded(
                child: AppButton(
                  label: S.current.logout,
                  variant: AppButtonVariant.danger,
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).maybePop();
                    bloc.add(const SettingsLogoutRequested());
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
