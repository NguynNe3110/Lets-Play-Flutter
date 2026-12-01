import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../app.dart';
import '../bloc/camera_home_bloc.dart';
import '../bloc/camera_home_event.dart';
import '../bloc/camera_home_state.dart';
import 'moment_spring_feed_view.dart';

Future<void> showFriendsAndRequestsSheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
}) {
  final targetController = TextEditingController();
  bloc.add(const FriendRequestFeedbackCleared());

  return showKeoBottomSheet<void>(
    context: context,
    title: 'Bạn bè & kết bạn',
    child: BlocProvider<CameraHomeBloc>.value(
      value: bloc,
      child: BlocConsumer<CameraHomeBloc, CameraHomeState>(
        listenWhen: (previous, current) =>
            previous.friendRequestSuccessMessage !=
                current.friendRequestSuccessMessage &&
            current.friendRequestSuccessMessage.isNotEmpty,
        listener: (context, state) {
          targetController.clear();
        },
        builder: (sheetContext, state) {
          final colors = AppColors.of(sheetContext);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FriendCodeCard(
                account: state.account,
                isAuthenticated: state.isAuthenticated,
                onLoginPressed: () {
                  Navigator.of(sheetContext, rootNavigator: true).pop();
                  if (GetIt.instance.isRegistered<AppNavigator>()) {
                    GetIt.instance.get<AppNavigator>().push(const AppRouteInfo.login());
                  }
                },
              ),
              SizedBox(height: Dimens.d14.responsive()),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AppTextField(
                      key: const Key('friend-code-input'),
                      controller: targetController,
                      hintText: 'Nhập mã kết bạn của bạn bè...',
                      enabled: !state.isSendingFriendRequest,
                      textInputAction: TextInputAction.send,
                      onChanged: (_) {
                        if (state.friendRequestErrorMessage.isNotEmpty ||
                            state.friendRequestSuccessMessage.isNotEmpty) {
                          bloc.add(const FriendRequestFeedbackCleared());
                        }
                      },
                      onSubmitted: (value) {
                        bloc.add(FriendRequestSent(targetAccountId: value));
                      },
                    ),
                  ),
                  SizedBox(width: Dimens.d8.responsive()),
                  AppButton(
                    key: const Key('send-friend-request-button'),
                    label: state.isSendingFriendRequest ? 'Đang gửi…' : 'Gửi',
                    size: AppButtonSize.small,
                    isLoading: state.isSendingFriendRequest,
                    onPressed: state.isSendingFriendRequest
                        ? null
                        : () {
                            bloc.add(
                              FriendRequestSent(
                                targetAccountId: targetController.text,
                              ),
                            );
                          },
                  ),
                ],
              ),
              if (state.friendRequestErrorMessage.isNotEmpty) ...[
                SizedBox(height: Dimens.d10.responsive()),
                Semantics(
                  liveRegion: true,
                  child: AppCallout(
                    message: state.friendRequestErrorMessage,
                    tone: AppCalloutTone.warningPeach,
                    icon: KeoIconType.info,
                  ),
                ),
              ] else if (state.friendRequestSuccessMessage.isNotEmpty) ...[
                SizedBox(height: Dimens.d10.responsive()),
                Semantics(
                  liveRegion: true,
                  child: AppCallout(
                    message: state.friendRequestSuccessMessage,
                    tone: AppCalloutTone.infoGreen,
                    icon: KeoIconType.check,
                  ),
                ),
              ],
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
                          size: Dimens.d44.responsive(),
                          tooltip: 'Chấp nhận',
                          onPressed: state.isRespondingFriendRequest
                              ? null
                              : () {
                                  bloc.add(
                                    FriendRequestResponded(
                                      requestId: req.id,
                                      accept: true,
                                    ),
                                  );
                                },
                        ),
                        SizedBox(width: Dimens.d6.responsive()),
                        AppIconButton(
                          icon: KeoIconType.close,
                          variant: AppIconButtonVariant.surface,
                          size: Dimens.d44.responsive(),
                          tooltip: 'Từ chối',
                          onPressed: state.isRespondingFriendRequest
                              ? null
                              : () {
                                  bloc.add(
                                    FriendRequestResponded(
                                      requestId: req.id,
                                      accept: false,
                                    ),
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
              ],
              if (state.friendRequests.outgoing.isNotEmpty) ...[
                SizedBox(height: Dimens.d16.responsive()),
                Text(
                  'Lời mời đã gửi (${state.friendRequests.outgoing.length})',
                  style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                ),
                SizedBox(height: Dimens.d8.responsive()),
                for (final req in state.friendRequests.outgoing)
                  AppListRow(
                    title: req.receiverDisplayName.isEmpty
                        ? req.receiverAccountId
                        : req.receiverDisplayName,
                    subtitle: 'Đang chờ đồng ý',
                    leading: AppAvatar(
                      name: req.receiverDisplayName.isEmpty ? 'U' : req.receiverDisplayName,
                      size: AppAvatarSize.small,
                    ),
                    trailing: const AppPill(
                      label: 'Đã gửi',
                      tone: AppPillTone.neutral,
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
                  description:
                      'Sao chép mã của bạn ở trên hoặc nhập mã của bạn bè để gửi lời mời.',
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
                      size: Dimens.d44.responsive(),
                      tooltip: 'Chặn',
                      onPressed: () {
                        bloc.add(UserBlockUpdated(userId: friend.accountId, block: true));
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
                          UserBlockUpdated(
                            userId: blocked.blockedAccountId,
                            block: false,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    ),
  );
}

Future<void> showCaptureDestinationsSheet({
  required BuildContext context,
  required CameraHomeBloc bloc,
}) {
  final draft = bloc.state.draft;
  var personalEnabled = draft?.personalEnabled ?? true;
  var audienceMode = draft?.audienceMode ?? PersonalAudienceMode.allFriendsSnapshot;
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
