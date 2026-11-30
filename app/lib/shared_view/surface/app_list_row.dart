import 'package:flutter/material.dart';

import '../../app.dart';

class AppListRow extends StatelessWidget {
  const AppListRow({
    required this.title,
    this.subtitle,
    this.statusPill,
    this.leading,
    this.trailing,
    this.amountText,
    this.isAmountPositive,
    this.showChevron = false,
    this.showDivider = true,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? statusPill;
  final Widget? leading;
  final Widget? trailing;
  final String? amountText;
  final bool? isAmountPositive;
  final bool showChevron;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final amountColor = switch (isAmountPositive) {
      true => colors.primaryColor,
      false => colors.orangeColor,
      null => colors.primaryTextColor,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: Dimens.d62.responsive()),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: Dimens.d12.responsive()),
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    SizedBox(width: Dimens.d12.responsive()),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.subStrong(
                            color: colors.primaryTextColor,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          SizedBox(height: Dimens.d3.responsive()),
                          Text(
                            subtitle!,
                            style: AppTextStyles.tiny(
                              color: colors.secondaryTextColor,
                            ),
                          ),
                        ],
                        if (statusPill != null) ...[
                          SizedBox(height: Dimens.d6.responsive()),
                          statusPill!,
                        ],
                      ],
                    ),
                  ),
                  if (amountText != null && amountText!.isNotEmpty) ...[
                    SizedBox(width: Dimens.d10.responsive()),
                    Text(
                      amountText!,
                      style: AppTextStyles.amount(color: amountColor),
                    ),
                  ],
                  if (trailing != null) ...[
                    SizedBox(width: Dimens.d10.responsive()),
                    trailing!,
                  ],
                  if (showChevron) ...[
                    SizedBox(width: Dimens.d8.responsive()),
                    KeoIcon(
                      KeoIconType.arrow,
                      size: Dimens.d15.responsive(),
                      color: colors.secondaryTextColor,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: colors.lineColor,
          ),
      ],
    );
  }
}
