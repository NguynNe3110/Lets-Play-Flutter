import 'package:cached_network_image/cached_network_image.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

class PhotoTile extends StatelessWidget {
  const PhotoTile({
    required this.imageUrl,
    this.authorName,
    this.authorAvatarUrl,
    this.dateLabel,
    this.showFooterInfo = true,
    this.borderRadius,
    this.onTap,
    super.key,
  });

  factory PhotoTile.fromPlacement({
    required PhotoPlacement placement,
    String? dateLabel,
    bool showFooterInfo = true,
    double? borderRadius,
    VoidCallback? onTap,
    Key? key,
  }) {
    final resolvedUrl = (placement.thumbnailUrl != null &&
            placement.thumbnailUrl!.isNotEmpty)
        ? placement.thumbnailUrl!
        : placement.url;

    return PhotoTile(
      key: key,
      imageUrl: resolvedUrl,
      authorName: placement.author.displayName,
      authorAvatarUrl: placement.author.avatarUrl,
      dateLabel: dateLabel,
      showFooterInfo: showFooterInfo,
      borderRadius: borderRadius,
      onTap: onTap,
    );
  }

  final String imageUrl;
  final String? authorName;
  final String? authorAvatarUrl;
  final String? dateLabel;
  final bool showFooterInfo;
  final double? borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final resolvedRadius = borderRadius ?? Dimens.d14.responsive();

    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(resolvedRadius),
        child: Material(
          color: colors.cameraStageColor,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _KeoPhotoImage(imageUrl: imageUrl),
                if (showFooterInfo &&
                    ((authorName != null && authorName!.isNotEmpty) ||
                        (dateLabel != null && dateLabel!.isNotEmpty)))
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        Dimens.d10.responsive(),
                        Dimens.d24.responsive(),
                        Dimens.d10.responsive(),
                        Dimens.d8.responsive(),
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            colors.photoOverlayColor,
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          if (authorName != null && authorName!.isNotEmpty)
                            Expanded(
                              child: Text(
                                authorName!,
                                style: AppTextStyles.micro(
                                  color: colors.onPrimaryColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          if (dateLabel != null && dateLabel!.isNotEmpty) ...[
                            SizedBox(width: Dimens.d4.responsive()),
                            Text(
                              dateLabel!,
                              style: AppTextStyles.micro(
                                color: colors.onPrimaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MomentPhotoCard extends StatelessWidget {
  const MomentPhotoCard({
    required this.imageUrl,
    required this.authorName,
    this.authorAvatarUrl,
    this.timeLabel,
    this.caption,
    this.isStageStyle = true,
    this.reactionBar,
    this.onImageTap,
    this.onMoreTap,
    this.onActionTap,
    this.actionLabel,
    super.key,
  });

  final String imageUrl;
  final String authorName;
  final String? authorAvatarUrl;
  final String? timeLabel;
  final String? caption;
  final bool isStageStyle;
  final Widget? reactionBar;
  final VoidCallback? onImageTap;
  final VoidCallback? onMoreTap;
  final VoidCallback? onActionTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    if (isStageStyle) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimens.d28.responsive()),
              child: Material(
                color: colors.cameraStageColor,
                child: InkWell(
                  onTap: onImageTap,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _KeoPhotoImage(imageUrl: imageUrl),
                      if (caption != null && caption!.isNotEmpty)
                        Positioned(
                          left: Dimens.d16.responsive(),
                          right: Dimens.d16.responsive(),
                          bottom: Dimens.d14.responsive(),
                          child: Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: Dimens.d14.responsive(),
                                vertical: Dimens.d7.responsive(),
                              ),
                              decoration: BoxDecoration(
                                color: colors.photoOverlayColor,
                                borderRadius: BorderRadius.circular(
                                  Dimens.d18.responsive(),
                                ),
                              ),
                              child: Text(
                                caption!,
                                style: AppTextStyles.button(
                                  color: colors.onPrimaryColor,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimens.d16.responsive(),
              vertical: Dimens.d10.responsive(),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppAvatar(
                  name: authorName,
                  imageUrl: authorAvatarUrl,
                  size: AppAvatarSize.small,
                ),
                SizedBox(width: Dimens.d8.responsive()),
                Flexible(
                  child: Text(
                    authorName,
                    style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (timeLabel != null && timeLabel!.isNotEmpty) ...[
                  SizedBox(width: Dimens.d6.responsive()),
                  Text(
                    timeLabel!,
                    style: AppTextStyles.tiny(color: colors.secondaryTextColor),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: Dimens.d26.responsive(),
      backgroundColor: colors.surfaceWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimens.d16.responsive(),
              vertical: Dimens.d12.responsive(),
            ),
            child: Row(
              children: [
                AppAvatar(
                  name: authorName,
                  imageUrl: authorAvatarUrl,
                  size: AppAvatarSize.medium,
                ),
                SizedBox(width: Dimens.d10.responsive()),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authorName,
                        style: AppTextStyles.button(color: colors.primaryTextColor),
                      ),
                      if (timeLabel != null && timeLabel!.isNotEmpty)
                        Text(
                          timeLabel!,
                          style: AppTextStyles.micro(
                            color: colors.secondaryTextColor,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onMoreTap != null)
                  AppIconButton(
                    icon: KeoIconType.more,
                    tooltip: 'Tùy chọn ảnh',
                    size: Dimens.d40.responsive(),
                    onPressed: onMoreTap,
                  ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 1,
            child: InkWell(
              onTap: onImageTap,
              child: _KeoPhotoImage(imageUrl: imageUrl),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(Dimens.d16.responsive()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (caption != null && caption!.isNotEmpty) ...[
                  Text(
                    caption!,
                    style: AppTextStyles.sub(color: colors.primaryTextColor),
                  ),
                  SizedBox(height: Dimens.d12.responsive()),
                ],
                Row(
                  children: [
                    if (reactionBar != null) Expanded(child: reactionBar!),
                    if (onActionTap != null && actionLabel != null)
                      AppButton(
                        label: actionLabel!,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.small,
                        onPressed: onActionTap,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeoPhotoImage extends StatelessWidget {
  const _KeoPhotoImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final url = imageUrl.trim();
    final isNetwork = url.startsWith('http://') || url.startsWith('https://');

    final placeholder = ColoredBox(
      color: colors.cameraStageColor,
      child: Center(
        child: KeoIcon(
          KeoIconType.gallery,
          size: Dimens.d28.responsive(),
          color: colors.secondaryTextColor,
        ),
      ),
    );

    if (!isNetwork) {
      return placeholder;
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, _) => placeholder,
      errorWidget: (context, _, _) => placeholder,
    );
  }
}
