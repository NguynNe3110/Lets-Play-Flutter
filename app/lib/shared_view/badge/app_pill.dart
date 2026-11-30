import 'package:flutter/material.dart';

import '../../app.dart';

enum AppPillTone {
  neutral,
  green,
  orange,
  purple,
  darkOverlay,
}

class AppPill extends StatelessWidget {
  const AppPill({
    required this.label,
    this.tone = AppPillTone.neutral,
    this.leadingIcon,
    this.showDot = false,
    super.key,
  });

  final String label;
  final AppPillTone tone;
  final KeoIconType? leadingIcon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final (backgroundColor, foregroundColor, borderColor) = switch (tone) {
      AppPillTone.neutral => (
          colors.paperColor,
          colors.primaryTextColor,
          colors.inputBorderColor,
        ),
      AppPillTone.green => (
          colors.paleGreenColor,
          colors.primaryColor,
          Colors.transparent,
        ),
      AppPillTone.orange => (
          colors.peachColor,
          colors.onPeachColor,
          Colors.transparent,
        ),
      AppPillTone.purple => (
          colors.purpleColor,
          colors.onPurpleColor,
          Colors.transparent,
        ),
      AppPillTone.darkOverlay => (
          colors.photoOverlayColor,
          colors.onPrimaryColor,
          Colors.transparent,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d10.responsive(),
        vertical: Dimens.d5.responsive(),
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimens.d50.responsive()),
        border: borderColor == Colors.transparent
            ? null
            : Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: Dimens.d6.responsive(),
              height: Dimens.d6.responsive(),
              decoration: BoxDecoration(
                color: foregroundColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: Dimens.d6.responsive()),
          ],
          if (leadingIcon != null) ...[
            KeoIcon(
              leadingIcon!,
              size: Dimens.d12.responsive(),
              color: foregroundColor,
            ),
            SizedBox(width: Dimens.d5.responsive()),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.micro(color: foregroundColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
