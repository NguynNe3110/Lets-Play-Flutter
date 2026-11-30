import 'package:flutter/material.dart';

import '../../app.dart';

enum AppButtonVariant {
  primary,
  outline,
  soft,
  danger,
  text,
}

enum AppButtonSize {
  regular,
  small,
}

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.outline,
    this.size = AppButtonSize.regular,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isExpanded = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final KeoIconType? leadingIcon;
  final KeoIconType? trailingIcon;
  final bool isLoading;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isEnabled = onPressed != null && !isLoading;

    final minHeight = size == AppButtonSize.regular
        ? Dimens.d48.responsive()
        : Dimens.d44.responsive();
    final radius = size == AppButtonSize.regular
        ? Dimens.d16.responsive()
        : Dimens.d14.responsive();
    final horizontalPadding = size == AppButtonSize.regular
        ? Dimens.d16.responsive()
        : Dimens.d12.responsive();
    final verticalPadding = size == AppButtonSize.regular
        ? Dimens.d11.responsive()
        : Dimens.d9.responsive();

    final backgroundColor = _resolveBackground(colors);
    final foregroundColor = _resolveForeground(colors);
    final borderColor = _resolveBorder(colors);

    final textStyle = switch (variant) {
      AppButtonVariant.primary => AppTextStyles.buttonPrimary(color: foregroundColor),
      _ => size == AppButtonSize.small
          ? AppTextStyles.buttonSmall(color: foregroundColor)
          : AppTextStyles.button(color: foregroundColor),
    };

    final iconSize = size == AppButtonSize.small
        ? Dimens.d16.responsive()
        : Dimens.d18.responsive();

    final content = Row(
      mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: variant == AppButtonVariant.text && !isExpanded
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: Dimens.d18.responsive(),
            height: Dimens.d18.responsive(),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          SizedBox(width: Dimens.d8.responsive()),
        ] else if (leadingIcon != null) ...[
          KeoIcon(
            leadingIcon!,
            size: iconSize,
            color: foregroundColor,
          ),
          SizedBox(width: Dimens.d8.responsive()),
        ],
        Flexible(
          child: Text(
            label,
            style: textStyle,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!isLoading && trailingIcon != null) ...[
          SizedBox(width: Dimens.d8.responsive()),
          KeoIcon(
            trailingIcon!,
            size: iconSize,
            color: foregroundColor,
          ),
        ],
      ],
    );

    final button = Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderColor != null
            ? BorderSide(color: borderColor, width: 1)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(radius),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: minHeight,
            minWidth: isExpanded ? double.infinity : 0,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: variant == AppButtonVariant.text ? 0 : horizontalPadding,
              vertical: verticalPadding,
            ),
            child: content,
          ),
        ),
      ),
    );

    if (onPressed == null && !isLoading) {
      return Opacity(
        opacity: 0.45,
        child: button,
      );
    }

    return button;
  }

  Color _resolveBackground(AppColors colors) {
    switch (variant) {
      case AppButtonVariant.primary:
        return colors.primaryColor;
      case AppButtonVariant.outline:
        return colors.surfaceWhite;
      case AppButtonVariant.soft:
        return colors.paleGreenColor;
      case AppButtonVariant.danger:
        return colors.dangerSurfaceColor;
      case AppButtonVariant.text:
        return Colors.transparent;
    }
  }

  Color _resolveForeground(AppColors colors) {
    switch (variant) {
      case AppButtonVariant.primary:
        return colors.onPrimaryColor;
      case AppButtonVariant.outline:
        return colors.primaryTextColor;
      case AppButtonVariant.soft:
        return colors.primaryColor;
      case AppButtonVariant.danger:
        return colors.orangeColor;
      case AppButtonVariant.text:
        return colors.primaryColor;
    }
  }

  Color? _resolveBorder(AppColors colors) {
    switch (variant) {
      case AppButtonVariant.primary:
        return colors.primaryColor;
      case AppButtonVariant.outline:
        return colors.lineColor;
      case AppButtonVariant.soft:
        return null;
      case AppButtonVariant.danger:
        return colors.dangerBorderColor;
      case AppButtonVariant.text:
        return null;
    }
  }
}
