import 'package:flutter/material.dart';

import '../../app.dart';

enum AppIconButtonVariant {
  ghost,
  pale,
  surface,
  darkOverlay,
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.variant = AppIconButtonVariant.ghost,
    this.size,
    this.iconSize,
    this.showNotificationDot = false,
    this.badgeCount = 0,
    super.key,
  });

  final KeoIconType icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final AppIconButtonVariant variant;
  final double? size;
  final double? iconSize;
  final bool showNotificationDot;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final resolvedSize = size ?? Dimens.d48.responsive();
    final resolvedIconSize = iconSize ?? Dimens.d20.responsive();

    final backgroundColor = switch (variant) {
      AppIconButtonVariant.ghost => Colors.transparent,
      AppIconButtonVariant.pale => colors.paleGreenColor,
      AppIconButtonVariant.surface => colors.paperColor,
      AppIconButtonVariant.darkOverlay => colors.photoOverlayColor,
    };

    final iconColor = switch (variant) {
      AppIconButtonVariant.darkOverlay => colors.onPrimaryColor,
      _ => colors.primaryTextColor,
    };

    final border = variant == AppIconButtonVariant.surface
        ? BorderSide(color: colors.lineColor, width: 1)
        : BorderSide.none;

    Widget button = Material(
      color: backgroundColor,
      shape: CircleBorder(side: border),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: resolvedSize,
          height: resolvedSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              KeoIcon(
                icon,
                size: resolvedIconSize,
                color: iconColor,
              ),
              if (badgeCount > 0)
                Positioned(
                  top: Dimens.d4.responsive(),
                  right: Dimens.d4.responsive(),
                  child: AppBadge(
                    count: badgeCount,
                    useAlertColor: true,
                  ),
                )
              else if (showNotificationDot)
                Positioned(
                  top: Dimens.d10.responsive(),
                  right: Dimens.d10.responsive(),
                  child: const AppBadge(
                    isDotOnly: true,
                    useAlertColor: true,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (onPressed == null) {
      button = Opacity(
        opacity: 0.35,
        child: button,
      );
    }

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Semantics(
        button: true,
        label: tooltip,
        child: Tooltip(
          message: tooltip!,
          child: button,
        ),
      );
    }

    return button;
  }
}
