import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../app.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  CommonAppBar({
    super.key,
    this.text,
    this.onLeadingPressed,
    this.onTitlePressed,
    this.leadingIcon = LeadingIcon.back,
    this.titleType = AppBarTitle.text,
    this.centerTitle,
    this.elevation,
    this.actions,
    this.height,
    this.automaticallyImplyLeading = true,
    this.flexibleSpace,
    this.bottom,
    this.shadowColor,
    this.shape,
    this.backgroundColor,
    this.foregroundColor,
    this.iconTheme,
    this.actionsIconTheme,
    this.primary = true,
    this.excludeHeaderSemantics = false,
    this.titleSpacing,
    this.toolbarOpacity = 1.0,
    this.bottomOpacity = 1.0,
    this.leadingWidth,
    this.titleTextStyle,
    this.systemOverlayStyle,
    this.leadingIconColor,
  }) : preferredSize = Size.fromHeight(
          height ?? Dimens.d60.responsive(),
        );

  final String? text;
  final VoidCallback? onLeadingPressed;
  final VoidCallback? onTitlePressed;
  final LeadingIcon leadingIcon;
  final AppBarTitle titleType;
  final bool? centerTitle;
  final double? elevation;
  final List<Widget>? actions;
  final double? height;
  final bool automaticallyImplyLeading;
  final Widget? flexibleSpace;
  final PreferredSizeWidget? bottom;
  final Color? shadowColor;
  final ShapeBorder? shape;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconThemeData? iconTheme;
  final IconThemeData? actionsIconTheme;
  final bool primary;
  final bool excludeHeaderSemantics;
  final double? titleSpacing;
  final double toolbarOpacity;
  final double bottomOpacity;
  final double? leadingWidth;
  final TextStyle? titleTextStyle;
  final Color? leadingIconColor;
  final SystemUiOverlayStyle? systemOverlayStyle;

  @override
  final Size preferredSize;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final showLeading =
        leadingIcon != LeadingIcon.hambuger && leadingIcon != LeadingIcon.none;

    return AppBar(
      toolbarHeight: preferredSize.height,
      automaticallyImplyLeading: automaticallyImplyLeading,
      flexibleSpace: flexibleSpace,
      bottom: bottom,
      shadowColor: shadowColor,
      shape: shape,
      backgroundColor: backgroundColor ?? colors.backgroundColor,
      surfaceTintColor: Colors.transparent,
      foregroundColor: foregroundColor ?? colors.primaryTextColor,
      iconTheme: iconTheme,
      actionsIconTheme: actionsIconTheme,
      primary: primary,
      excludeHeaderSemantics: excludeHeaderSemantics,
      titleSpacing: titleSpacing,
      toolbarOpacity: toolbarOpacity,
      bottomOpacity: bottomOpacity,
      leadingWidth: leadingWidth ?? (showLeading ? Dimens.d64.responsive() : null),
      systemOverlayStyle: systemOverlayStyle,
      leading: showLeading
          ? Center(
              child: Padding(
                padding: EdgeInsets.only(left: Dimens.d12.responsive()),
                child: AppIconButton(
                  icon: leadingIcon == LeadingIcon.close
                      ? KeoIconType.close
                      : KeoIconType.back,
                  tooltip: leadingIcon == LeadingIcon.close ? 'Đóng' : 'Quay lại',
                  variant: AppIconButtonVariant.pale,
                  size: Dimens.d44.responsive(),
                  onPressed:
                      onLeadingPressed ?? () => context.read<AppNavigator>().pop(),
                ),
              ),
            )
          : null,
      centerTitle: centerTitle ?? true,
      title: GestureDetector(
        onTap: onTitlePressed,
        behavior: HitTestBehavior.translucent,
        child: titleType == AppBarTitle.text
            ? Text(
                text ?? '',
                style: titleTextStyle ??
                    AppTextStyles.h2(color: colors.primaryTextColor),
              )
            : titleType == AppBarTitle.logo
                ? Assets.images.logo.svg(
                    width: Dimens.d24.responsive(),
                    height: Dimens.d24.responsive(),
                  )
                : null,
      ),
      actions: actions,
      elevation: elevation ?? 0,
      scrolledUnderElevation: 0,
    );
  }
}

enum LeadingIcon {
  back,
  close,
  hambuger,
  none,
}

enum AppBarTitle {
  logo,
  text,
  none,
}
