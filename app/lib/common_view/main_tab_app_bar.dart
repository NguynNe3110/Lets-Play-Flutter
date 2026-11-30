import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../app.dart';

/// Shared header for the four main tabs. The tab owns its center content.
class MainTabAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainTabAppBar({
    required this.title,
    this.subtitle,
    this.centerWidget,
    this.profileName = '?',
    this.profileAvatarUrl,
    this.hasUnreadNotifications = false,
    this.onNotificationsPressed,
    this.onProfilePressed,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? centerWidget;
  final String profileName;
  final String? profileAvatarUrl;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onProfilePressed;

  @override
  Size get preferredSize => Size.fromHeight(Dimens.d68.responsive());

  @override
  Widget build(BuildContext context) {
    return KeoAppHeader(
      title: title,
      centerWidget: centerWidget,
      leadingTooltip: hasUnreadNotifications ? 'Thông báo mới' : 'Thông báo',
      showLeadingNotificationDot: hasUnreadNotifications,
      onLeadingPressed: onNotificationsPressed ?? () => _showNotifications(context),
      profileName: profileName.trim().isEmpty ? '?' : profileName,
      profileAvatarUrl: profileAvatarUrl,
      onProfilePressed: onProfilePressed ?? () => _showProfile(context),
    );
  }

  // The main tabs do not have notification/profile data yet. Callers can
  // replace these previews with their own navigation callbacks when connected.
  void _showNotifications(BuildContext context) {
    if (GetIt.instance.isRegistered<AppNavigator>()) {
      GetIt.instance.get<AppNavigator>().push(const AppRouteInfo.notifications());

      return;
    }

    showKeoBottomSheet<void>(
      context: context,
      title: 'Thông báo',
      child: const AppEmptyState(
        icon: KeoIconType.bell,
        title: 'Thông báo của bạn',
        description: 'Các thông báo sẽ xuất hiện tại đây.',
      ),
    );
  }

  void _showProfile(BuildContext context) {
    if (GetIt.instance.isRegistered<AppNavigator>()) {
      GetIt.instance.get<AppNavigator>().push(const AppRouteInfo.settings());

      return;
    }

    showKeoBottomSheet<void>(
      context: context,
      title: 'Tài khoản',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAvatar(
            name: profileName,
            imageUrl: profileAvatarUrl,
            size: AppAvatarSize.large,
            backgroundColor: AppColors.of(context).paleGreenColor,
          ),
          SizedBox(height: Dimens.d16.responsive()),
          Text(
            profileName.trim().isEmpty || profileName == '?'
                ? 'Chưa có thông tin tài khoản.'
                : profileName,
            style: AppTextStyles.bodyStrong(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
