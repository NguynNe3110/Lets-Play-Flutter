import 'package:flutter/material.dart';

import '../../app.dart';

class KeoAppHeader extends StatelessWidget implements PreferredSizeWidget {
  KeoAppHeader({
    this.title,
    this.centerWidget,
    this.leadingIcon = KeoIconType.bell,
    this.leadingTooltip,
    this.onLeadingPressed,
    this.showLeadingNotificationDot = false,
    this.profileName,
    this.profileAvatarUrl,
    this.onProfilePressed,
    this.trailingWidget,
    this.height,
    super.key,
  }) : preferredSize = Size.fromHeight(height ?? Dimens.d68.responsive());

  final String? title;
  final Widget? centerWidget;
  final KeoIconType? leadingIcon;
  final String? leadingTooltip;
  final VoidCallback? onLeadingPressed;
  final bool showLeadingNotificationDot;
  final String? profileName;
  final String? profileAvatarUrl;
  final VoidCallback? onProfilePressed;
  final Widget? trailingWidget;
  final double? height;

  @override
  final Size preferredSize;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final slotSize = Dimens.d48.responsive();

    Widget leadingSlot = SizedBox(width: slotSize, height: slotSize);
    if (leadingIcon != null) {
      leadingSlot = AppIconButton(
        icon: leadingIcon!,
        tooltip: leadingTooltip,
        variant: AppIconButtonVariant.pale,
        size: slotSize,
        showNotificationDot: showLeadingNotificationDot,
        onPressed: onLeadingPressed,
      );
    }

    Widget trailingSlot = SizedBox(width: slotSize, height: slotSize);
    if (trailingWidget != null) {
      trailingSlot = SizedBox(
        width: slotSize,
        height: slotSize,
        child: Center(child: trailingWidget),
      );
    } else if (profileName != null && profileName!.isNotEmpty) {
      trailingSlot = Semantics(
        button: onProfilePressed != null,
        label: 'Tài khoản',
        child: InkWell(
          onTap: onProfilePressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: slotSize,
            height: slotSize,
            child: Center(
              child: AppAvatar(
                name: profileName!,
                imageUrl: profileAvatarUrl,
                backgroundColor: colors.paleGreenColor,
                size: AppAvatarSize.medium,
                borderColor: colors.paperColor,
              ),
            ),
          ),
        ),
      );
    }

    final resolvedCenter = centerWidget ??
        (title != null && title!.isNotEmpty
            ? Text(
                title!,
                style: AppTextStyles.h2(color: colors.primaryTextColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              )
            : const SizedBox.shrink());

    return SafeArea(
      bottom: false,
      child: Container(
        height: preferredSize.height,
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.d20.responsive(),
          vertical: Dimens.d8.responsive(),
        ),
        color: colors.backgroundColor,
        child: Row(
          children: [
            leadingSlot,
            SizedBox(width: Dimens.d6.responsive()),
            Expanded(
              child: Center(child: resolvedCenter),
            ),
            SizedBox(width: Dimens.d6.responsive()),
            trailingSlot,
          ],
        ),
      ),
    );
  }
}

class KeoFriendsPill extends StatelessWidget {
  const KeoFriendsPill({
    required this.label,
    this.leadingIcon = KeoIconType.users,
    this.trailingIcon,
    this.onPressed,
    super.key,
  });

  final String label;
  final KeoIconType? leadingIcon;
  final KeoIconType? trailingIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = BorderRadius.circular(Dimens.d30.responsive());

    return Material(
      color: colors.paleGreenColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: Dimens.d48.responsive()),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimens.d17.responsive(),
              vertical: Dimens.d10.responsive(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leadingIcon != null) ...[
                  KeoIcon(
                    leadingIcon!,
                    size: Dimens.d19.responsive(),
                    color: colors.primaryTextColor,
                  ),
                  SizedBox(width: Dimens.d9.responsive()),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: AppTextStyles.bodyStrong(color: colors.primaryTextColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailingIcon != null) ...[
                  SizedBox(width: Dimens.d7.responsive()),
                  KeoIcon(
                    trailingIcon!,
                    size: Dimens.d15.responsive(),
                    color: colors.primaryTextColor,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
