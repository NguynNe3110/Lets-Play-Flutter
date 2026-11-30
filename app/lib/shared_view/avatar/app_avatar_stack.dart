import 'package:flutter/material.dart';

import '../../app.dart';

class AppAvatarItem {
  const AppAvatarItem({
    required this.id,
    required this.name,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String? imageUrl;
}

class AppAvatarStack extends StatelessWidget {
  const AppAvatarStack({
    required this.items,
    this.maxVisible = 5,
    this.size = AppAvatarSize.small,
    super.key,
  });

  final List<AppAvatarItem> items;
  final int maxVisible;
  final AppAvatarSize size;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final colors = AppColors.of(context);
    final diameter = switch (size) {
      AppAvatarSize.small => Dimens.d28.responsive(),
      AppAvatarSize.medium => Dimens.d42.responsive(),
      AppAvatarSize.chatList => Dimens.d61.responsive(),
      AppAvatarSize.large => Dimens.d66.responsive(),
    };
    final overlap = Dimens.d7.responsive();
    final step = diameter - overlap;

    final visibleItems = items.take(maxVisible).toList(growable: false);
    final overflowCount = items.length - visibleItems.length;
    final totalSlots = visibleItems.length + (overflowCount > 0 ? 1 : 0);
    final totalWidth = diameter + (totalSlots - 1) * step;

    return SizedBox(
      width: totalWidth,
      height: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < visibleItems.length; i++)
            Positioned(
              left: i * step,
              child: AppAvatar(
                name: visibleItems[i].name,
                imageUrl: visibleItems[i].imageUrl,
                size: size,
                borderColor: colors.paperColor,
              ),
            ),
          if (overflowCount > 0)
            Positioned(
              left: visibleItems.length * step,
              child: Container(
                width: diameter,
                height: diameter,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.paleGreenColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.paperColor,
                    width: Dimens.d2.responsive(),
                  ),
                ),
                child: Text(
                  '+$overflowCount',
                  style: AppTextStyles.micro(color: colors.primaryColor),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
