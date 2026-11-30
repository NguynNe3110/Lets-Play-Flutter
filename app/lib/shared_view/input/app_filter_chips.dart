import 'package:flutter/material.dart';

import '../../app.dart';

class AppFilterChipItem<T> {
  const AppFilterChipItem({
    required this.value,
    required this.label,
    this.icon,
    this.avatarName,
    this.avatarUrl,
  });

  final T value;
  final String label;
  final KeoIconType? icon;
  final String? avatarName;
  final String? avatarUrl;
}

class AppFilterChips<T> extends StatelessWidget {
  const AppFilterChips({
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.wrap = false,
    super.key,
  });

  final List<AppFilterChipItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final spacing = Dimens.d8.responsive();
    final chips = items
        .map(
          (item) => _FilterChipButton(
            item: item,
            selected: item.value == selectedValue,
            onTap: () => onSelected(item.value),
          ),
        )
        .toList(growable: false);

    if (wrap) {
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: chips,
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            chips[i],
          ],
        ],
      ),
    );
  }
}

class _FilterChipButton<T> extends StatelessWidget {
  const _FilterChipButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppFilterChipItem<T> item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = BorderRadius.circular(Dimens.d24.responsive());

    final backgroundColor = selected ? colors.primaryColor : colors.paleGreenColor;
    final foregroundColor = selected ? colors.onPrimaryColor : colors.secondaryTextColor;
    final hasAvatar = item.avatarName != null && item.avatarName!.isNotEmpty;

    return Material(
      color: backgroundColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: Dimens.d44.responsive()),
          child: Padding(
            padding: EdgeInsets.only(
              left: hasAvatar ? Dimens.d6.responsive() : Dimens.d14.responsive(),
              right: Dimens.d14.responsive(),
              top: Dimens.d6.responsive(),
              bottom: Dimens.d6.responsive(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasAvatar) ...[
                  AppAvatar(
                    name: item.avatarName!,
                    imageUrl: item.avatarUrl,
                    size: AppAvatarSize.small,
                    borderColor: colors.paperColor,
                  ),
                  SizedBox(width: Dimens.d7.responsive()),
                ] else if (item.icon != null) ...[
                  KeoIcon(
                    item.icon!,
                    size: Dimens.d15.responsive(),
                    color: foregroundColor,
                  ),
                  SizedBox(width: Dimens.d6.responsive()),
                ],
                Text(
                  item.label,
                  style: AppTextStyles.buttonSmall(color: foregroundColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
