import 'package:flutter/material.dart';

import '../../app.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.subtitle,
    this.trailing,
    this.isPageTitle = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool isPageTitle;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: isPageTitle
                    ? AppTextStyles.h1(color: colors.primaryTextColor)
                    : AppTextStyles.h2(color: colors.primaryTextColor),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                SizedBox(height: Dimens.d4.responsive()),
                Text(
                  subtitle!,
                  style: AppTextStyles.sub(color: colors.secondaryTextColor),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: Dimens.d12.responsive()),
          trailing!,
        ],
      ],
    );
  }
}
