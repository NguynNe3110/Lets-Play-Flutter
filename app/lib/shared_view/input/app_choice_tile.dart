import 'package:flutter/material.dart';

import '../../app.dart';

class AppChoiceTile extends StatelessWidget {
  const AppChoiceTile({
    required this.title,
    required this.selected,
    this.subtitle,
    this.onChanged,
    this.isRadio = false,
    this.enabled = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final bool isRadio;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = BorderRadius.circular(Dimens.d14.responsive());

    final backgroundColor = selected ? colors.paleGreenColor : colors.surfaceWhite;
    final borderColor = selected ? colors.primaryColor : colors.lineColor;

    final indicatorSize = Dimens.d20.responsive();

    final indicator = Container(
      width: indicatorSize,
      height: indicatorSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.primaryColor : colors.surfaceWhite,
        shape: isRadio ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isRadio ? null : BorderRadius.circular(Dimens.d6.responsive()),
        border: Border.all(
          color: selected ? colors.primaryColor : colors.inputBorderColor,
          width: Dimens.d2.responsive(),
        ),
      ),
      child: selected
          ? isRadio
              ? Container(
                  width: Dimens.d8.responsive(),
                  height: Dimens.d8.responsive(),
                  decoration: BoxDecoration(
                    color: colors.onPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                )
              : KeoIcon(
                  KeoIconType.check,
                  size: Dimens.d13.responsive(),
                  color: colors.onPrimaryColor,
                )
          : null,
    );

    final tile = Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: InkWell(
        onTap: enabled && onChanged != null ? () => onChanged!(!selected) : null,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: Dimens.d48.responsive()),
          child: Padding(
            padding: EdgeInsets.all(Dimens.d14.responsive()),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: Dimens.d2.responsive()),
                  child: indicator,
                ),
                SizedBox(width: Dimens.d10.responsive()),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        SizedBox(height: Dimens.d3.responsive()),
                        Text(
                          subtitle!,
                          style: AppTextStyles.tiny(color: colors.secondaryTextColor),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!enabled) {
      return Opacity(
        opacity: 0.45,
        child: tile,
      );
    }

    return tile;
  }
}
