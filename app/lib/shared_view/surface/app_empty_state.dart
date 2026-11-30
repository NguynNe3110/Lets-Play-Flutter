import 'package:flutter/material.dart';

import '../../app.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    this.description,
    this.icon = KeoIconType.leaf,
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final KeoIconType icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.d16.responsive(),
          vertical: Dimens.d48.responsive(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KeoIcon(
              icon,
              size: Dimens.d32.responsive(),
              color: colors.secondaryTextColor,
            ),
            SizedBox(height: Dimens.d14.responsive()),
            Text(
              title,
              style: AppTextStyles.h3(color: colors.primaryTextColor),
              textAlign: TextAlign.center,
            ),
            if (description != null && description!.isNotEmpty) ...[
              SizedBox(height: Dimens.d6.responsive()),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: Dimens.d320.responsive()),
                child: Text(
                  description!,
                  style: AppTextStyles.sub(color: colors.secondaryTextColor),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (action != null) ...[
              SizedBox(height: Dimens.d18.responsive()),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
