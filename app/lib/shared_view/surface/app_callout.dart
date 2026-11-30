import 'package:flutter/material.dart';

import '../../app.dart';

enum AppCalloutTone {
  neutral,
  infoGreen,
  warningPeach,
}

class AppCallout extends StatelessWidget {
  const AppCallout({
    required this.message,
    this.title,
    this.icon,
    this.tone = AppCalloutTone.neutral,
    this.trailing,
    super.key,
  });

  final String message;
  final String? title;
  final KeoIconType? icon;
  final AppCalloutTone tone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final (backgroundColor, foregroundColor, borderColor) = switch (tone) {
      AppCalloutTone.neutral => (
          colors.surfaceWhite,
          colors.tertiaryTextColor,
          colors.subtleBorderColor,
        ),
      AppCalloutTone.infoGreen => (
          colors.paleGreenColor,
          colors.primaryColor,
          Colors.transparent,
        ),
      AppCalloutTone.warningPeach => (
          colors.peachColor,
          colors.onPeachColor,
          colors.dangerBorderColor,
        ),
    };

    return Container(
      padding: EdgeInsets.all(Dimens.d14.responsive()),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimens.d15.responsive()),
        border: borderColor == Colors.transparent
            ? null
            : Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: EdgeInsets.only(top: Dimens.d2.responsive()),
              child: KeoIcon(
                icon!,
                size: Dimens.d18.responsive(),
                color: foregroundColor,
              ),
            ),
            SizedBox(width: Dimens.d10.responsive()),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: AppTextStyles.tinyStrong(color: foregroundColor),
                  ),
                  SizedBox(height: Dimens.d3.responsive()),
                ],
                Text(
                  message,
                  style: AppTextStyles.tiny(color: foregroundColor).copyWith(
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: Dimens.d10.responsive()),
            trailing!,
          ],
        ],
      ),
    );
  }
}
