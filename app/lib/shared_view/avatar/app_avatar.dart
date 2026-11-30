import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

enum AppAvatarSize {
  small,
  medium,
  chatList,
  large,
}

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.name,
    this.imageUrl,
    this.backgroundColor,
    this.size = AppAvatarSize.medium,
    this.hasUnreadRing = false,
    this.borderColor,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final Color? backgroundColor;
  final AppAvatarSize size;
  final bool hasUnreadRing;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final diameter = switch (size) {
      AppAvatarSize.small => Dimens.d28.responsive(),
      AppAvatarSize.medium => Dimens.d42.responsive(),
      AppAvatarSize.chatList => Dimens.d61.responsive(),
      AppAvatarSize.large => Dimens.d66.responsive(),
    };

    final fontSize = switch (size) {
      AppAvatarSize.small => Dimens.d10.responsive(),
      AppAvatarSize.medium => Dimens.d15.responsive(),
      AppAvatarSize.chatList => Dimens.d22.responsive(),
      AppAvatarSize.large => Dimens.d25.responsive(),
    };

    final borderWidth = switch (size) {
      AppAvatarSize.chatList => Dimens.d3.responsive(),
      _ => Dimens.d2.responsive(),
    };

    final resolvedBackground = backgroundColor ?? _resolvePaletteColor(colors);
    final resolvedBorderColor = hasUnreadRing
        ? colors.primaryColor
        : (borderColor ?? colors.subtleBorderColor);

    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
    final url = imageUrl?.trim() ?? '';
    final hasNetworkImage = url.startsWith('http://') || url.startsWith('https://');

    final textFallback = Center(
      child: Text(
        initial,
        style: AppTextStyles.bodyStrong(color: colors.primaryTextColor).copyWith(
          fontSize: fontSize,
          height: 1,
        ),
      ),
    );

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: resolvedBackground,
        shape: BoxShape.circle,
        border: Border.all(
          color: resolvedBorderColor,
          width: borderWidth,
        ),
      ),
      child: ClipOval(
        child: hasNetworkImage
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (context, _) => textFallback,
                errorWidget: (context, _, _) => textFallback,
              )
            : textFallback,
      ),
    );
  }

  Color _resolvePaletteColor(AppColors colors) {
    final palette = colors.avatarPalette;
    if (palette.isEmpty) {
      return colors.paleGreenColor;
    }
    final index = name.hashCode.abs() % palette.length;

    return palette[index];
  }
}
