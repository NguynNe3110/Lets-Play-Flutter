import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app.dart';

class KeoNavItemData {
  const KeoNavItemData({
    required this.label,
    required this.icon,
    this.badgeCount = 0,
  });

  final String label;
  final KeoIconType icon;
  final int badgeCount;
}

class KeoBottomNavBar extends StatelessWidget {
  const KeoBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<KeoNavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final outerRadius = BorderRadius.circular(Dimens.d40.responsive());

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: Dimens.d24.responsive(),
          right: Dimens.d24.responsive(),
          bottom: Dimens.d16.responsive(),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Dimens.d280.responsive()),
            child: Container(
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
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: EdgeInsets.all(Dimens.d5.responsive()),
                    decoration: BoxDecoration(
                      color: colors.navBarBackground,
                      borderRadius: outerRadius,
                      border: Border.all(color: colors.navBarBorder, width: 1),
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            child: _NavDockButton(
                              item: items[i],
                              active: i == currentIndex,
                              onTap: () => onTap(i),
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

class _NavDockButton extends StatelessWidget {
  const _NavDockButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final KeoNavItemData item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final itemRadius = BorderRadius.circular(Dimens.d30.responsive());
    final foreground = active ? colors.onPrimaryColor : colors.secondaryTextColor;

    return Semantics(
      selected: active,
      button: true,
      label: item.label,
      child: Material(
        color: active ? colors.primaryColor : Colors.transparent,
        borderRadius: itemRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: itemRadius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: Dimens.d55.responsive()),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Dimens.d2.responsive(),
                vertical: Dimens.d6.responsive(),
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
                        size: Dimens.d22.responsive(),
                        color: foreground,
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
                  SizedBox(height: Dimens.d3.responsive()),
                  Text(
                    item.label,
                    style: AppTextStyles.micro(color: foreground).copyWith(
                      fontSize: Dimens.d9.responsive(),
                      height: 1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
