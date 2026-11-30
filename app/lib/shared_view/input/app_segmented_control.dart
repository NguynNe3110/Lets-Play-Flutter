import 'package:flutter/material.dart';

import '../../app.dart';

class AppSegmentItem<T> {
  const AppSegmentItem({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    super.key,
  });

  final List<AppSegmentItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final outerRadius = BorderRadius.circular(Dimens.d17.responsive());
    final itemRadius = BorderRadius.circular(Dimens.d13.responsive());

    return Container(
      padding: EdgeInsets.all(Dimens.d4.responsive()),
      decoration: BoxDecoration(
        color: colors.paleGreenColor,
        borderRadius: outerRadius,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: Dimens.d4.responsive()),
            Expanded(
              child: _SegmentButton(
                label: items[i].label,
                selected: items[i].value == selectedValue,
                itemRadius: itemRadius,
                onTap: () => onChanged(items[i].value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.itemRadius,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final BorderRadius itemRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: selected ? colors.paperColor : Colors.transparent,
      borderRadius: itemRadius,
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: itemRadius,
        child: Container(
          constraints: BoxConstraints(minHeight: Dimens.d44.responsive()),
          padding: EdgeInsets.symmetric(
            horizontal: Dimens.d8.responsive(),
            vertical: Dimens.d8.responsive(),
          ),
          alignment: Alignment.center,
          decoration: selected
              ? BoxDecoration(
                  borderRadius: itemRadius,
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadowColor,
                      blurRadius: Dimens.d6.responsive(),
                      offset: Offset(0, Dimens.d2.responsive()),
                    ),
                  ],
                )
              : null,
          child: Text(
            label,
            style: AppTextStyles.tinyStrong(
              color: selected ? colors.primaryColor : colors.secondaryTextColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
