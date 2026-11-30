
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../resource/styles/app_colors.dart';
import 'dart:ui';

import 'package:flutter/cupertino.dart';

import '../resource/styles/app_text_styles.dart';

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

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
          child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadowColor,
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ) ,
              child: Material(
                color: colors.navBarBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                  side: BorderSide(
                    color: colors.navBarBorder,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                    padding: const EdgeInsets.all(5),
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
    final disableAnimations = MediaQuery.of(context).disableAnimations;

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
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: AnimatedContainer(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: selected ? colors.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(30),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 8,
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
                    const SizedBox(height: 4),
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