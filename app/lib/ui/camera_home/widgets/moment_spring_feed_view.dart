import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/camera_home_state.dart';

Map<PhotoReaction, int> buildPlacementReactionCounts(PhotoPlacement placement) {
  if (placement.reactionCount <= 0) {
    return const <PhotoReaction, int>{};
  }
  final key = placement.myReaction ?? PhotoReaction.heart;

  return <PhotoReaction, int>{key: placement.reactionCount};
}

class MomentSpringFeedView extends StatefulWidget {
  const MomentSpringFeedView({
    required this.state,
    required this.onBackToCamera,
    required this.onOpenAuthorFilter,
    required this.onAxisChanged,
    required this.onGridToggled,
    required this.onIndexChanged,
    required this.onOpenPhotoDetail,
    required this.onOpenOwnActivity,
    required this.onOpenPrivateReply,
    required this.onReactionTap,
    super.key,
  });

  final CameraHomeState state;
  final VoidCallback onBackToCamera;
  final VoidCallback onOpenAuthorFilter;
  final ValueChanged<SpringAxis> onAxisChanged;
  final VoidCallback onGridToggled;
  final ValueChanged<int> onIndexChanged;
  final ValueChanged<PhotoPlacement> onOpenPhotoDetail;
  final ValueChanged<PhotoPlacement> onOpenOwnActivity;
  final ValueChanged<PhotoPlacement> onOpenPrivateReply;
  final void Function(PhotoPlacement placement, PhotoReaction reaction) onReactionTap;

  @override
  State<MomentSpringFeedView> createState() => _MomentSpringFeedViewState();
}

class _MomentSpringFeedViewState extends State<MomentSpringFeedView> {
  double _dragDelta = 0;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final items = widget.state.filteredFeed;
    final activeIndex = items.isEmpty
        ? 0
        : widget.state.feedIndex.clamp(0, items.length - 1);

    return Column(
      children: [
        _buildTopControls(items.length),
        Expanded(
          child: items.isEmpty
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) > 280) {
                      widget.onBackToCamera();
                    }
                  },
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(Dimens.d24.responsive()),
                      child: AppEmptyState(
                        icon: KeoIconType.camera,
                        title: 'Chưa có khoảnh khắc nào',
                        description: 'Hãy chụp tấm ảnh đầu tiên hoặc đổi bộ lọc tác giả.',
                        action: AppButton(
                          label: 'Quay lại camera',
                          variant: AppButtonVariant.primary,
                          onPressed: widget.onBackToCamera,
                        ),
                      ),
                    ),
                  ),
                )
              : widget.state.isFeedGrid
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragEnd: (details) {
                        if ((details.primaryVelocity ?? 0) > 280) {
                          widget.onBackToCamera();
                        }
                      },
                      child: _buildGridFeed(items),
                    )
                  : _buildSpringHelixFeed(context, colors, items, activeIndex),
        ),
      ],
    );
  }

  Widget _buildTopControls(int totalCount) {
    if (totalCount == 0) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimens.d16.responsive(),
        Dimens.d8.responsive(),
        Dimens.d16.responsive(),
        Dimens.d8.responsive(),
      ),
      child: Row(
        children: [
          if (!widget.state.isFeedGrid)
            Expanded(
              child: AppSegmentedControl<SpringAxis>(
                selectedValue: widget.state.springAxis,
                onChanged: widget.onAxisChanged,
                items: const [
                  AppSegmentItem(value: SpringAxis.x, label: 'Trục X'),
                  AppSegmentItem(value: SpringAxis.y, label: 'Trục Y'),
                ],
              ),
            )
          else
            const Spacer(),
          SizedBox(width: Dimens.d10.responsive()),
          AppIconButton(
            icon: widget.state.isFeedGrid ? KeoIconType.camera : KeoIconType.grid,
            variant: widget.state.isFeedGrid
                ? AppIconButtonVariant.pale
                : AppIconButtonVariant.surface,
            size: Dimens.d40.responsive(),
            tooltip: widget.state.isFeedGrid ? 'Xem dạng 3D' : 'Xem dạng lưới',
            onPressed: widget.onGridToggled,
          ),
        ],
      ),
    );
  }

  Widget _buildGridFeed(List<PhotoPlacement> items) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        Dimens.d16.responsive(),
        Dimens.d8.responsive(),
        Dimens.d16.responsive(),
        FloatingBottomNav.scrollBottomPadding(context),
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: Dimens.d8.responsive(),
        mainAxisSpacing: Dimens.d8.responsive(),
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return PhotoTile.fromPlacement(
          placement: item,
          showFooterInfo: true,
          onTap: () => widget.onOpenPhotoDetail(item),
        );
      },
    );
  }

  Widget _buildSpringHelixFeed(
    BuildContext context,
    AppColors colors,
    List<PhotoPlacement> items,
    int activeIndex,
  ) {
    final current = items[activeIndex];
    final isOwn = widget.state.account?.id != null &&
        current.author.id == widget.state.account!.id;
    final visibleOffsets = <int>[-2, -1, 1, 2, 0];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: widget.state.springAxis == SpringAxis.x
          ? (details) {
              setState(() {
                _dragDelta += details.delta.dx;
              });
            }
          : null,
      onHorizontalDragEnd: widget.state.springAxis == SpringAxis.x
          ? (details) => _commitSwipe(
                velocity: details.primaryVelocity ?? 0,
                activeIndex: activeIndex,
                maxIndex: items.length - 1,
              )
          : (details) {
              if ((details.primaryVelocity ?? 0) > 280) {
                widget.onBackToCamera();
              }
            },
      onVerticalDragUpdate: widget.state.springAxis == SpringAxis.y
          ? (details) {
              setState(() {
                _dragDelta += details.delta.dy;
              });
            }
          : null,
      onVerticalDragEnd: widget.state.springAxis == SpringAxis.y
          ? (details) => _commitSwipe(
                velocity: details.primaryVelocity ?? 0,
                activeIndex: activeIndex,
                maxIndex: items.length - 1,
              )
          : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Dimens.d16.responsive(),
          Dimens.d4.responsive(),
          Dimens.d16.responsive(),
          FloatingBottomNav.dockReservedHeight(context) + Dimens.d16.responsive(),
        ),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxByHeight = math.max(
                    Dimens.d80.responsive(),
                    constraints.maxHeight - Dimens.d56.responsive(),
                  );
                  final cardWidth = math.min(
                    constraints.maxWidth * 0.9,
                    math.min(Dimens.d320.responsive(), maxByHeight),
                  );

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final offset in visibleOffsets)
                        if (activeIndex + offset >= 0 && activeIndex + offset < items.length)
                          _buildHelixItem(
                            placement: items[activeIndex + offset],
                            offset: offset.toDouble() + (_dragDelta / 220).clamp(-0.9, 0.9),
                            cardWidth: cardWidth,
                            onTap: () {
                              if (offset == 0) {
                                widget.onOpenPhotoDetail(items[activeIndex]);
                              } else {
                                widget.onIndexChanged(activeIndex + offset);
                              }
                            },
                          ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: Dimens.d10.responsive()),
            if (isOwn)
              _buildOwnActivityBar(colors, current)
            else
              HistoryReplyBar(
                isOwnPhoto: false,
                counts: buildPlacementReactionCounts(current),
                myReaction: current.myReaction,
                onPromptTap: () => widget.onOpenPrivateReply(current),
                onReactionTap: (reaction) => widget.onReactionTap(current, reaction),
              ),
            SizedBox(height: Dimens.d10.responsive()),
            _buildPagerRow(activeIndex, items.length),
          ],
        ),
      ),
    );
  }

  Widget _buildHelixItem({
    required PhotoPlacement placement,
    required double offset,
    required double cardWidth,
    required VoidCallback onTap,
  }) {
    final absOffset = offset.abs();
    final opacity = (1.0 - absOffset * 0.34).clamp(0.18, 1.0);
    final scale = (1.0 - absOffset * 0.14).clamp(0.72, 1.0);
    final matrix = Matrix4.identity()..setEntry(3, 2, 0.0009);

    if (widget.state.springAxis == SpringAxis.x) {
      matrix
        ..translateByDouble(offset * cardWidth * 0.42, absOffset * 10, -absOffset * 90, 1)
        ..rotateY((-offset * 0.24).clamp(-0.6, 0.6))
        ..scaleByDouble(scale, scale, 1, 1);
    } else {
      matrix
        ..translateByDouble(0, offset * cardWidth * 0.36, -absOffset * 90, 1)
        ..rotateX((offset * 0.22).clamp(-0.55, 0.55))
        ..scaleByDouble(scale, scale, 1, 1);
    }

    return AnimatedContainer(
      duration: _dragDelta == 0 ? const Duration(milliseconds: 240) : Duration.zero,
      curve: Curves.easeOutCubic,
      transform: matrix,
      transformAlignment: Alignment.center,
      child: Opacity(
        opacity: opacity,
        child: SizedBox(
          width: cardWidth,
          child: MomentPhotoCard(
            imageUrl: placement.url,
            authorName: placement.author.displayName,
            authorAvatarUrl: placement.author.avatarUrl,
            caption: placement.caption,
            timeLabel: _formatTimeAgo(placement.createdAt),
            isStageStyle: true,
            onImageTap: onTap,
          ),
        ),
      ),
    );
  }

  Widget _buildOwnActivityBar(
    AppColors colors,
    PhotoPlacement current,
  ) {
    final totalReactions = current.reactionCount;

    return GestureDetector(
      onTap: () => widget.onOpenOwnActivity(current),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.d16.responsive(),
          vertical: Dimens.d12.responsive(),
        ),
        decoration: BoxDecoration(
          color: colors.paleGreenColor,
          borderRadius: BorderRadius.circular(Dimens.d24.responsive()),
        ),
        child: Row(
          children: [
            KeoIcon(
              KeoIconType.heart,
              size: Dimens.d18.responsive(),
              color: colors.primaryColor,
            ),
            SizedBox(width: Dimens.d8.responsive()),
            Expanded(
              child: Text(
                totalReactions > 0
                    ? 'Hoạt động · $totalReactions cảm xúc'
                    : 'Hoạt động · Ảnh của bạn',
                style: AppTextStyles.subStrong(color: colors.primaryDarkColor),
              ),
            ),
            KeoIcon(
              KeoIconType.more,
              size: Dimens.d18.responsive(),
              color: colors.primaryDarkColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagerRow(
    int activeIndex,
    int totalCount,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppIconButton(
          icon: KeoIconType.back,
          variant: AppIconButtonVariant.surface,
          size: Dimens.d36.responsive(),
          tooltip: 'Ảnh trước',
          onPressed: activeIndex > 0 ? () => widget.onIndexChanged(activeIndex - 1) : null,
        ),
        SizedBox(width: Dimens.d12.responsive()),
        AppPill(
          label: '${activeIndex + 1} / $totalCount',
          tone: AppPillTone.neutral,
        ),
        SizedBox(width: Dimens.d12.responsive()),
        AppIconButton(
          icon: KeoIconType.arrow,
          variant: AppIconButtonVariant.surface,
          size: Dimens.d36.responsive(),
          tooltip: 'Ảnh tiếp',
          onPressed:
              activeIndex < totalCount - 1 ? () => widget.onIndexChanged(activeIndex + 1) : null,
        ),
      ],
    );
  }

  void _commitSwipe({
    required double velocity,
    required int activeIndex,
    required int maxIndex,
  }) {
    final moved = _dragDelta;
    setState(() {
      _dragDelta = 0;
    });

    if (moved < -55 || velocity < -320) {
      if (activeIndex < maxIndex) {
        widget.onIndexChanged(activeIndex + 1);
      }

      return;
    }

    if (moved > 55 || velocity > 320) {
      if (activeIndex > 0) {
        widget.onIndexChanged(activeIndex - 1);
      } else {
        widget.onBackToCamera();
      }
    }
  }

  String _formatTimeAgo(DateTime? parsed) {
    if (parsed == null) {
      return '';
    }
    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.inMinutes < 1) {
      return 'Vừa xong';
    }
    if (diff.inHours < 1) {
      return '${diff.inMinutes} phút trước';
    }
    if (diff.inDays < 1) {
      return '${diff.inHours} giờ trước';
    }

    return '${diff.inDays} ngày trước';
  }
}
