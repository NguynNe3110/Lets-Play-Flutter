import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/camera_home_state.dart';

/// Room albums sit left of the origin; friends sit to its right.
class CaptureRecipientStrip extends StatefulWidget {
  const CaptureRecipientStrip({
    required this.draft,
    required this.friends,
    required this.rooms,
    required this.isEnabled,
    required this.onAllFriendsToggled,
    required this.onFriendToggled,
    required this.onRoomToggled,
    super.key,
  });

  final CaptureDraftState draft;
  final List<Friend> friends;
  final List<MyRoom> rooms;
  final bool isEnabled;
  final VoidCallback onAllFriendsToggled;
  final ValueChanged<String> onFriendToggled;
  final ValueChanged<String> onRoomToggled;

  static double heightOf(BuildContext context) =>
      Dimens.d48.responsive() +
      Dimens.d6.responsive() +
      MediaQuery.textScalerOf(context).scale(Dimens.d12.responsive()) * 1.5 +
      Dimens.d8.responsive();

  @override
  State<CaptureRecipientStrip> createState() => _CaptureRecipientStripState();
}

class _CaptureRecipientStripState extends State<CaptureRecipientStrip> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(
      initialScrollOffset: widget.rooms.length * Dimens.d76.responsive(),
      keepScrollOffset: false,
    );
  }

  @override
  void didUpdateWidget(covariant CaptureRecipientStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rooms.length != widget.rooms.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scrollController.hasClients) {
          _scrollController.jumpTo(widget.rooms.length * Dimens.d76.responsive());
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final isAll = draft.personalEnabled &&
        draft.audienceMode == PersonalAudienceMode.allFriendsSnapshot;
    final colors = AppColors.of(context);
    final itemWidth = Dimens.d76.responsive();

    return SizedBox(
      height: CaptureRecipientStrip.heightOf(context),
      child: LayoutBuilder(
        builder: (context, constraints) => ListView.builder(
          key: const ValueKey('capture-recipient-list'),
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          itemExtent: itemWidth,
          padding: EdgeInsets.symmetric(
            horizontal: math.max(0, (constraints.maxWidth - itemWidth) / 2),
          ),
          itemCount: widget.rooms.length + 1 + widget.friends.length,
          itemBuilder: (context, index) {
            if (index < widget.rooms.length) {
              final room = widget.rooms[widget.rooms.length - index - 1];

              return _RecipientToggle(
                key: ValueKey('recipient-room-${room.roomId}'),
                label: room.name,
                semanticLabel: 'Chia sẻ vào album phòng ${room.name}',
                isSelected: draft.roomId == room.roomId,
                onTap: widget.isEnabled ? () => widget.onRoomToggled(room.roomId) : null,
                avatar: KeoIcon(
                  KeoIconType.gallery,
                  color: colors.primaryColor,
                  size: Dimens.d20.responsive(),
                ),
              );
            }
            if (index == widget.rooms.length) {
              return _RecipientToggle(
                key: const ValueKey('recipient-all-friends'),
                label: 'Tất cả',
                semanticLabel: 'Chia sẻ với tất cả bạn bè',
                isSelected: isAll,
                onTap: widget.isEnabled ? widget.onAllFriendsToggled : null,
                avatar: KeoIcon(
                  KeoIconType.users,
                  color: colors.primaryColor,
                  size: Dimens.d20.responsive(),
                ),
              );
            }
            final friend = widget.friends[index - widget.rooms.length - 1];

            return _RecipientToggle(
              key: ValueKey('recipient-friend-${friend.accountId}'),
              label: friend.displayName,
              semanticLabel: 'Chia sẻ với ${friend.displayName}',
              isSelected: draft.personalEnabled &&
                  draft.audienceMode == PersonalAudienceMode.selectedFriends &&
                  draft.selectedFriendIds.contains(friend.accountId),
              onTap: widget.isEnabled ? () => widget.onFriendToggled(friend.accountId) : null,
              avatar: AppAvatar(
                name: friend.displayName,
                imageUrl: friend.avatarUrl,
                borderColor: Colors.transparent,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RecipientToggle extends StatelessWidget {
  const _RecipientToggle({
    required this.label,
    required this.semanticLabel,
    required this.isSelected,
    required this.avatar,
    required this.onTap,
    super.key,
  });

  final String label;
  final String semanticLabel;
  final bool isSelected;
  final Widget avatar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: semanticLabel,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Dimens.d12.responsive()),
            child: Opacity(
              opacity: onTap == null ? 0.45 : 1,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimens.d4.responsive()),
                child: Column(
                  children: [
                    Container(
                      width: Dimens.d48.responsive(),
                      height: Dimens.d48.responsive(),
                      padding: EdgeInsets.all(Dimens.d3.responsive()),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? colors.primaryColor : colors.lineColor,
                          width: isSelected ? Dimens.d2.responsive() : Dimens.d1.responsive(),
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.paleGreenColor,
                        ),
                        child: Center(child: avatar),
                      ),
                    ),
                    SizedBox(height: Dimens.d6.responsive()),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.sub(
                        color: isSelected ? colors.primaryColor : colors.secondaryTextColor,
                      ).copyWith(
                        fontSize: Dimens.d12.responsive(),
                        height: 1.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
