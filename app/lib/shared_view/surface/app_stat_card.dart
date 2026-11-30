import 'package:flutter/material.dart';

import '../../app.dart';

class AppStatCard extends StatelessWidget {
  const AppStatCard({
    required this.label,
    required this.value,
    this.caption,
    this.isAccent = false,
    super.key,
  });

  final String label;
  final String value;
  final String? caption;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final backgroundColor = isAccent ? colors.primaryColor : colors.paperColor;
    final borderColor = isAccent ? colors.primaryColor : colors.lineColor;
    final labelColor = isAccent ? colors.paleGreenColor : colors.secondaryTextColor;
    final valueColor = isAccent ? colors.onPrimaryColor : colors.primaryTextColor;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d12.responsive(),
        vertical: Dimens.d14.responsive(),
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimens.d18.responsive()),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextStyles.micro(color: labelColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: Dimens.d6.responsive()),
          Text(
            value,
            style: AppTextStyles.statValue(color: valueColor),
          ),
          if (caption != null && caption!.isNotEmpty) ...[
            SizedBox(height: Dimens.d4.responsive()),
            Text(
              caption!,
              style: AppTextStyles.micro(color: labelColor),
            ),
          ],
        ],
      ),
    );
  }
}
