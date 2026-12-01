import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/camera_home_state.dart';

enum _RecipientVisualKind {
  friend,
  roomAlbum,
}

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
    this.onAddFriendTap,
    super.key,
  });

  final CaptureDraftState draft;
  final List<Friend> friends;
  final List<MyRoom> rooms;
  final bool isEnabled;
  final VoidCallback onAllFriendsToggled;
  final ValueChanged<String> onFriendToggled;
  final ValueChanged<String> onRoomToggled;
  final VoidCallback? onAddFriendTap;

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
    final showAddFriendSlot = widget.friends.isEmpty && widget.onAddFriendTap != null;
    final friendSlotCount = showAddFriendSlot ? 1 : widget.friends.length;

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
          itemCount: widget.rooms.length + 1 + friendSlotCount,
          itemBuilder: (context, index) {
            if (index < widget.rooms.length) {
              final room = widget.rooms[widget.rooms.length - index - 1];
              final isSelected = draft.roomId == room.roomId;

              return _RecipientToggle(
                key: ValueKey('recipient-room-${room.roomId}'),
                label: room.name,
                semanticLabel: 'Chia sẻ vào album phòng ${room.name}',
                isSelected: isSelected,
                kind: _RecipientVisualKind.roomAlbum,
                onTap: widget.isEnabled ? () => widget.onRoomToggled(room.roomId) : null,
                avatar: KeoIcon(
                  KeoIconType.gallery,
                  color: isSelected ? colors.orangeColor : colors.onPeachColor,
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
                kind: _RecipientVisualKind.friend,
                onTap: widget.isEnabled ? widget.onAllFriendsToggled : null,
                avatar: KeoIcon(
                  KeoIconType.users,
                  color: colors.primaryColor,
                  size: Dimens.d20.responsive(),
                ),
              );
            }
            if (showAddFriendSlot) {
              return _RecipientToggle(
                key: const ValueKey('recipient-add-friend'),
                label: 'Kết bạn',
                semanticLabel: 'Mở danh sách kết bạn',
                isSelected: false,
                kind: _RecipientVisualKind.friend,
                onTap: widget.isEnabled ? widget.onAddFriendTap : null,
                avatar: KeoIcon(
                  KeoIconType.plus,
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
              kind: _RecipientVisualKind.friend,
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
    required this.kind,
    required this.avatar,
    required this.onTap,
    super.key,
  });

  final String label;
  final String semanticLabel;
  final bool isSelected;
  final _RecipientVisualKind kind;
  final Widget avatar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isRoom = kind == _RecipientVisualKind.roomAlbum;

    final borderColor = isRoom
        ? (isSelected ? colors.orangeColor : colors.dangerBorderColor)
        : (isSelected ? colors.primaryColor : colors.lineColor);
    final circleBackground = isRoom ? colors.peachColor : colors.paleGreenColor;
    final labelColor = isRoom
        ? (isSelected ? colors.orangeColor : colors.onPeachColor)
        : (isSelected ? colors.primaryColor : colors.secondaryTextColor);
    final checkBadgeColor = isRoom ? colors.orangeColor : colors.primaryColor;
    final checkIconColor = isRoom ? colors.paperColor : colors.onPrimaryColor;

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
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: Dimens.d48.responsive(),
                          height: Dimens.d48.responsive(),
                          padding: EdgeInsets.all(Dimens.d3.responsive()),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: borderColor,
                              width: isSelected
                                  ? Dimens.d2.responsive()
                                  : Dimens.d1.responsive(),
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: circleBackground,
                            ),
                            child: Center(child: avatar),
                          ),
                        ),
                        if (isSelected)
                          Positioned(
                            right: -Dimens.d1.responsive(),
                            bottom: -Dimens.d1.responsive(),
                            child: Container(
                              width: Dimens.d16.responsive(),
                              height: Dimens.d16.responsive(),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: checkBadgeColor,
                                border: Border.all(
                                  color: colors.paperColor,
                                  width: Dimens.d1.responsive(),
                                ),
                              ),
                              child: Center(
                                child: KeoIcon(
                                  KeoIconType.check,
                                  size: Dimens.d10.responsive(),
                                  color: checkIconColor,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: Dimens.d6.responsive()),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.sub(
                        color: labelColor,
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
