import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/camera_home_bloc.dart';
import '../bloc/camera_home_event.dart';
import 'moment_spring_feed_view.dart';

Future<void> showFriendsAndRequestsSheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
}) {
  final targetController = TextEditingController();

  return showKeoBottomSheet<void>(
    context: context,
    title: 'Bạn bè & Lời mời',
    child: StatefulBuilder(
      builder: (context, setModalState) {
        final state = bloc.state;
        final colors = AppColors.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: targetController,
                    hintText: 'Nhập mã tài khoản để kết bạn...',
                  ),
                ),
                SizedBox(width: Dimens.d8.responsive()),
                AppButton(
                  label: 'Gửi',
                  size: AppButtonSize.small,
                  onPressed: () {
                    final target = targetController.text.trim();
                    if (target.isEmpty) {
                      return;
                    }
                    bloc.add(FriendRequestSent(targetAccountId: target));
                    targetController.clear();
                    setModalState(() {});
                  },
                ),
              ],
            ),
            if (state.friendRequests.incoming.isNotEmpty) ...[
              SizedBox(height: Dimens.d16.responsive()),
              Text(
                'Lời mời đang chờ (${state.friendRequests.incoming.length})',
                style: AppTextStyles.subStrong(color: colors.primaryTextColor),
              ),
              SizedBox(height: Dimens.d8.responsive()),
              for (final req in state.friendRequests.incoming)
                AppListRow(
                  title: req.senderDisplayName.isEmpty
                      ? req.senderAccountId
                      : req.senderDisplayName,
                  subtitle: 'Muốn kết bạn với bạn',
                  leading: AppAvatar(
                    name: req.senderDisplayName.isEmpty ? 'U' : req.senderDisplayName,
                    size: AppAvatarSize.small,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIconButton(
                        icon: KeoIconType.check,
                        variant: AppIconButtonVariant.pale,
                        size: Dimens.d36.responsive(),
                        tooltip: 'Chấp nhận',
                        onPressed: () {
                          bloc.add(FriendRequestResponded(requestId: req.id, accept: true));
                          setModalState(() {});
                        },
                      ),
                      SizedBox(width: Dimens.d6.responsive()),
                      AppIconButton(
                        icon: KeoIconType.close,
                        variant: AppIconButtonVariant.surface,
                        size: Dimens.d36.responsive(),
                        tooltip: 'Từ chối',
                        onPressed: () {
                          bloc.add(FriendRequestResponded(requestId: req.id, accept: false));
                          setModalState(() {});
                        },
                      ),
                    ],
                  ),
                ),
            ],
            SizedBox(height: Dimens.d16.responsive()),
            Text(
              'Bạn bè (${state.friends.length})',
              style: AppTextStyles.subStrong(color: colors.primaryTextColor),
            ),
            SizedBox(height: Dimens.d8.responsive()),
            if (state.friends.isEmpty)
              const AppEmptyState(
                icon: KeoIconType.users,
                title: 'Chưa có bạn bè nào',
                description: 'Hãy gửi lời mời kết bạn hoặc tham gia phòng.',
              )
            else
              for (final friend in state.friends)
                AppListRow(
                  title: friend.displayName,
                  subtitle: friend.email.isEmpty ? 'Bạn bè' : friend.email,
                  leading: AppAvatar(
                    name: friend.displayName,
                    imageUrl: friend.avatarUrl,
                    size: AppAvatarSize.small,
                  ),
                  trailing: AppIconButton(
                    icon: KeoIconType.lock,
                    variant: AppIconButtonVariant.ghost,
                    size: Dimens.d36.responsive(),
                    tooltip: 'Chặn',
                    onPressed: () {
                      bloc.add(UserBlockUpdated(userId: friend.accountId, block: true));
                      Navigator.of(context, rootNavigator: true).pop();
                    },
                  ),
                ),
            if (state.blockedUsers.isNotEmpty) ...[
              SizedBox(height: Dimens.d16.responsive()),
              Text(
                'Đã chặn (${state.blockedUsers.length})',
                style: AppTextStyles.subStrong(color: colors.tertiaryTextColor),
              ),
              SizedBox(height: Dimens.d8.responsive()),
              for (final blocked in state.blockedUsers)
                AppListRow(
                  title: blocked.blockedDisplayName.isEmpty
                      ? blocked.blockedAccountId
                      : blocked.blockedDisplayName,
                  subtitle: 'Đang chặn',
                  trailing: AppButton(
                    label: 'Bỏ chặn',
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.small,
                    onPressed: () {
                      bloc.add(
                        UserBlockUpdated(userId: blocked.blockedAccountId, block: false),
                      );
                      Navigator.of(context, rootNavigator: true).pop();
                    },
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}

Future<void> showCaptureDestinationsSheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
}) {
  final draft = bloc.state.draft;
  var personalEnabled = draft?.personalEnabled ?? true;
  var audienceMode = draft?.audienceMode ?? PersonalAudienceMode.owner;
  final selectedFriendIds = List<String>.from(draft?.selectedFriendIds ?? const <String>[]);
  var roomId = draft?.roomId;

  return showKeoBottomSheet<void>(
    context: context,
    title: 'Gửi ảnh đến đâu?',
    child: StatefulBuilder(
      builder: (context, setModalState) {
        final colors = AppColors.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppChoiceTile(
              title: 'Đăng lên dòng cá nhân',
              subtitle: 'Lưu trong khoảnh khắc của bạn và bạn bè được chọn',
              selected: personalEnabled,
              onChanged: (_) => setModalState(() => personalEnabled = !personalEnabled),
            ),
            if (personalEnabled) ...[
              SizedBox(height: Dimens.d8.responsive()),
              AppChoiceTile(
                title: 'Chỉ mình tôi',
                isRadio: true,
                selected: audienceMode == PersonalAudienceMode.owner,
                onChanged: (_) =>
                    setModalState(() => audienceMode = PersonalAudienceMode.owner),
              ),
              SizedBox(height: Dimens.d6.responsive()),
              AppChoiceTile(
                title: 'Tất cả bạn bè',
                isRadio: true,
                selected: audienceMode == PersonalAudienceMode.allFriendsSnapshot,
                onChanged: (_) => setModalState(
                  () => audienceMode = PersonalAudienceMode.allFriendsSnapshot,
                ),
              ),
              SizedBox(height: Dimens.d6.responsive()),
              AppChoiceTile(
                title: 'Chọn bạn bè cụ thể',
                isRadio: true,
                selected: audienceMode == PersonalAudienceMode.selectedFriends,
                onChanged: (_) => setModalState(
                  () => audienceMode = PersonalAudienceMode.selectedFriends,
                ),
              ),
              if (audienceMode == PersonalAudienceMode.selectedFriends) ...[
                SizedBox(height: Dimens.d8.responsive()),
                for (final friend in bloc.state.friends)
                  CheckboxListTile(
                    value: selectedFriendIds.contains(friend.accountId),
                    title: Text(
                      friend.displayName,
                      style: AppTextStyles.body(color: colors.primaryTextColor),
                    ),
                    onChanged: (checked) {
                      setModalState(() {
                        if (checked == true) {
                          selectedFriendIds.add(friend.accountId);
                        } else {
                          selectedFriendIds.remove(friend.accountId);
                        }
                      });
                    },
                  ),
              ],
            ],
            SizedBox(height: Dimens.d16.responsive()),
            Text(
              'Gửi vào phòng',
              style: AppTextStyles.subStrong(color: colors.primaryTextColor),
            ),
            SizedBox(height: Dimens.d8.responsive()),
            AppChoiceTile(
              title: 'Không gửi vào phòng',
              isRadio: true,
              selected: roomId == null || roomId!.isEmpty,
              onChanged: (_) => setModalState(() => roomId = null),
            ),
            for (final room in bloc.state.myRooms) ...[
              SizedBox(height: Dimens.d6.responsive()),
              AppChoiceTile(
                title: room.name,
                subtitle: '${room.memberCount} thành viên',
                isRadio: true,
                selected: roomId == room.roomId,
                onChanged: (_) => setModalState(() => roomId = room.roomId),
              ),
            ],
            SizedBox(height: Dimens.d18.responsive()),
            AppButton(
              label: 'Xong',
              variant: AppButtonVariant.primary,
              isExpanded: true,
              onPressed: () {
                bloc.add(
                  CameraDraftDestinationUpdated(
                    personalEnabled: personalEnabled,
                    audienceMode: audienceMode,
                    selectedFriendIds: selectedFriendIds,
                    roomId: roomId,
                  ),
                );
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ],
        );
      },
    ),
  );
}

Future<void> showAuthorFilterSheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
}) {
  final authors = <String, SocialUser>{};
  for (final item in bloc.state.feed) {
    authors[item.author.id] = item.author;
  }

  return showKeoBottomSheet<void>(
    context: context,
    title: 'Chọn ảnh muốn xem',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChoiceTile(
          title: 'Mọi người',
          isRadio: true,
          selected: bloc.state.authorFilterId == null,
          onChanged: (_) {
            bloc.add(const FeedAuthorFilterChanged(authorId: null));
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
        for (final author in authors.values) ...[
          SizedBox(height: Dimens.d8.responsive()),
          AppChoiceTile(
            title: author.displayName,
            isRadio: true,
            selected: bloc.state.authorFilterId == author.id,
            onChanged: (_) {
              bloc.add(FeedAuthorFilterChanged(authorId: author.id));
              Navigator.of(context, rootNavigator: true).pop();
            },
          ),
        ],
      ],
    ),
  );
}

Future<void> showPhotoDetailSheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
  required PhotoPlacement placement,
  required VoidCallback onReplyPrivately,
}) {
  final commentController = TextEditingController();
  var comments = <PhotoComment>[];
  var loadingComments = placement.kind == PlacementKind.room;
  var sendingComment = false;
  var didFetch = false;

  return showKeoBottomSheet<void>(
    context: context,
    title: placement.author.displayName,
    child: StatefulBuilder(
      builder: (context, setModalState) {
        final colors = AppColors.of(context);
        final isOwn = bloc.state.account?.id != null &&
            placement.author.id == bloc.state.account!.id;

        if (!didFetch && placement.kind == PlacementKind.room) {
          didFetch = true;
          bloc.fetchPlacementComments(placement.placementId).then((list) {
            if (!context.mounted) {
              return;
            }
            setModalState(() {
              comments = list;
              loadingComments = false;
            });
          });
        }

        final currentPlacement = bloc.state.feed.firstWhere(
          (p) => p.placementId == placement.placementId,
          orElse: () => placement,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  currentPlacement.url,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (currentPlacement.caption != null && currentPlacement.caption!.isNotEmpty) ...[
              SizedBox(height: Dimens.d12.responsive()),
              Text(
                currentPlacement.caption!,
                style: AppTextStyles.body(color: colors.primaryTextColor),
              ),
            ],
            SizedBox(height: Dimens.d12.responsive()),
            ReactionBar(
              counts: buildPlacementReactionCounts(currentPlacement),
              myReaction: currentPlacement.myReaction,
              onReactionTap: (reaction) {
                bloc.add(
                  PhotoReactionToggled(
                    placementId: currentPlacement.placementId,
                    reaction: reaction,
                  ),
                );
                setModalState(() {});
              },
            ),
            SizedBox(height: Dimens.d14.responsive()),
            if (!isOwn)
              AppButton(
                label: 'Trả lời riêng qua tin nhắn',
                variant: AppButtonVariant.soft,
                leadingIcon: KeoIconType.chat,
                isExpanded: true,
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  onReplyPrivately();
                },
              )
            else
              AppButton(
                label: 'Quản lý ảnh',
                variant: AppButtonVariant.outline,
                leadingIcon: KeoIconType.settings,
                isExpanded: true,
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  showManagePhotoSheet(
                    context: context,
                    bloc: bloc,
                    placement: currentPlacement,
                  );
                },
              ),
            if (currentPlacement.kind == PlacementKind.room) ...[
              SizedBox(height: Dimens.d16.responsive()),
              Text(
                'Bình luận trong phòng',
                style: AppTextStyles.subStrong(color: colors.primaryTextColor),
              ),
              SizedBox(height: Dimens.d8.responsive()),
              if (loadingComments)
                const Center(child: CircularProgressIndicator())
              else if (comments.isEmpty)
                Text(
                  'Chưa có bình luận nào.',
                  style: AppTextStyles.sub(color: colors.tertiaryTextColor),
                )
              else
                for (final comment in comments)
                  CommentItem.fromPhotoComment(
                    comment: comment,
                    onDelete: comment.writtenByMe
                        ? () async {
                            final ok = await bloc.removePhotoComment(comment.id);
                            if (ok && context.mounted) {
                              setModalState(() {
                                comments = comments.where((c) => c.id != comment.id).toList();
                              });
                            }
                          }
                        : null,
                  ),
              SizedBox(height: Dimens.d10.responsive()),
              CommentComposerBar(
                controller: commentController,
                isSending: sendingComment,
                onSend: () async {
                  final text = commentController.text.trim();
                  if (text.isEmpty || sendingComment) {
                    return;
                  }
                  setModalState(() => sendingComment = true);
                  final created = await bloc.submitPlacementComment(
                    placementId: currentPlacement.placementId,
                    text: text,
                  );
                  if (!context.mounted) {
                    return;
                  }
                  setModalState(() {
                    sendingComment = false;
                    if (created != null) {
                      comments = [...comments, created];
                      commentController.clear();
                    }
                  });
                },
              ),
            ],
          ],
        );
      },
    ),
  );
}

Future<void> showOwnPhotoActivitySheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
  required PhotoPlacement placement,
}) {
  return showKeoBottomSheet<void>(
    context: context,
    title: 'Hoạt động trên ảnh',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReactionBar(
          counts: buildPlacementReactionCounts(placement),
          myReaction: placement.myReaction,
          enabled: false,
        ),
        SizedBox(height: Dimens.d16.responsive()),
        AppButton(
          label: 'Quản lý nơi hiển thị / Xóa ảnh',
          variant: AppButtonVariant.outline,
          isExpanded: true,
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
            showManagePhotoSheet(
              context: context,
              bloc: bloc,
              placement: placement,
            );
          },
        ),
      ],
    ),
  );
}

Future<void> showManagePhotoSheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
  required PhotoPlacement placement,
}) {
  return showKeoBottomSheet<void>(
    context: context,
    title: 'Quản lý ảnh',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final room in bloc.state.myRooms)
          Padding(
            padding: EdgeInsets.only(bottom: Dimens.d8.responsive()),
            child: AppButton(
              label: 'Chia sẻ thêm vào phòng "${room.name}"',
              variant: AppButtonVariant.soft,
              isExpanded: true,
              onPressed: () {
                bloc.add(
                  MomentPlacementAdded(
                    momentId: placement.momentId,
                    roomId: room.roomId,
                  ),
                );
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ),
        AppButton(
          label: 'Gỡ khỏi vị trí hiện tại',
          variant: AppButtonVariant.outline,
          isExpanded: true,
          onPressed: () {
            bloc.add(PlacementRemoved(placementId: placement.placementId));
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
        SizedBox(height: Dimens.d8.responsive()),
        AppButton(
          label: 'Xóa vĩnh viễn khoảnh khắc',
          variant: AppButtonVariant.danger,
          isExpanded: true,
          onPressed: () {
            bloc.add(MomentDeleted(momentId: placement.momentId));
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
      ],
    ),
  );
}
