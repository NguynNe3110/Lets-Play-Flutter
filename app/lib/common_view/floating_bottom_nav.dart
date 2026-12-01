import 'dart:ui';

import 'package:flutter/material.dart';

import '../app.dart';

class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<KeoNavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static double pillHeight(BuildContext context) => Dimens.d66.responsive();

  static double bottomMargin(BuildContext context) => Dimens.d16.responsive();

  static double dockReservedHeight(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + bottomMargin(context) + pillHeight(context);

  static double scrollBottomPadding(BuildContext context, {double? extra}) =>
      dockReservedHeight(context) + (extra ?? Dimens.d24.responsive());

  static double fabBottomOffset(BuildContext context, {double? gap}) =>
      dockReservedHeight(context) + (gap ?? Dimens.d16.responsive());

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final outerRadius = BorderRadius.circular(Dimens.d40.responsive());

    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimens.d24.responsive(),
        0,
        Dimens.d24.responsive(),
        bottomInset + bottomMargin(context),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        widthFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Dimens.d280.responsive()),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: outerRadius,
              boxShadow: [
                BoxShadow(
                  color: colors.shadowColor,
                  blurRadius: Dimens.d30.responsive(),
                  offset: Offset(0, Dimens.d8.responsive()),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: outerRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Material(
                  color: colors.navBarBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: outerRadius,
                    side: BorderSide(color: colors.navBarBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: EdgeInsets.all(Dimens.d5.responsive()),
                    child: Row(
                      children: [
                        for (var index = 0; index < items.length; index++)
                          Expanded(
                            child: _FloatingNavItem(
                              item: items[index],
                              selected: currentIndex == index,
                              onTap: () => onTap(index),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavItem extends StatelessWidget {
  const _FloatingNavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final KeoNavItemData item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final foregroundColor = selected
        ? colors.onPrimaryColor
        : colors.secondaryTextColor;

    return Semantics(
      label: item.label,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimens.d1.responsive()),
        child: AnimatedContainer(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: selected ? colors.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(Dimens.d30.responsive()),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(Dimens.d30.responsive()),
              child: Container(
                constraints: BoxConstraints(minHeight: Dimens.d56.responsive()),
                padding: EdgeInsets.symmetric(
                  horizontal: Dimens.d4.responsive(),
                  vertical: Dimens.d8.responsive(),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        KeoIcon(
                          item.icon,
                          size: Dimens.d23.responsive(),
                          color: foregroundColor,
                        ),
                        if (item.badgeCount > 0)
                          Positioned(
                            right: -Dimens.d10.responsive(),
                            top: -Dimens.d6.responsive(),
                            child: AppBadge(
                              count: item.badgeCount,
                              useAlertColor: true,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: Dimens.d4.responsive()),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.micro(
                        color: foregroundColor,
                      ).copyWith(
                        fontFamily: AppTextStyles.fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
