import 'package:flutter/material.dart';

import '../../app.dart';

class AppBadge extends StatelessWidget {
  const AppBadge({
    this.count = 0,
    this.isDotOnly = false,
    this.useAlertColor = false,
    super.key,
  });

  final int count;
  final bool isDotOnly;
  final bool useAlertColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final backgroundColor = useAlertColor ? colors.orangeColor : colors.primaryColor;

    if (isDotOnly) {
      return Container(
        width: Dimens.d8.responsive(),
        height: Dimens.d8.responsive(),
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
      );
    }

    if (count <= 0) {
      return const SizedBox.shrink();
    }

    final text = count > 99 ? '99+' : '$count';

    return Container(
      constraints: BoxConstraints(
        minWidth: Dimens.d18.responsive(),
        minHeight: Dimens.d18.responsive(),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d5.responsive(),
        vertical: Dimens.d1.responsive(),
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimens.d12.responsive()),
      ),
      child: Text(
        text,
        style: AppTextStyles.micro(color: colors.onPrimaryColor),
      ),
    );
  }
}
