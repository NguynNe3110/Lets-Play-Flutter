import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app.dart';
import '../bloc/room_detail_bloc.dart';
import '../bloc/room_detail_event.dart';
import '../bloc/room_detail_state.dart';

class RoomAlbumTab extends StatelessWidget {
  const RoomAlbumTab({
    required this.state,
    required this.bloc,
    super.key,
  });

  final RoomDetailState state;
  final RoomDetailBloc bloc;

  @override
  Widget build(BuildContext context) {
    final album = state.album;
    final colors = AppColors.of(context);
    final isWritable = album?.effectiveWriteState != AlbumWriteState.readOnly;
    final allPhotos = state.albumPhotos;
    final contributors = <String, String>{};
    for (final photo in allPhotos) {
      if (photo.author.id.isNotEmpty) {
        contributors[photo.author.id] = photo.author.displayName;
      }
    }

    final filteredPhotos = allPhotos.where((photo) {
      if (state.albumAuthorFilter.isNotEmpty &&
          photo.author.id != state.albumAuthorFilter) {
        return false;
      }

      return true;
    }).toList(growable: false);

    final commentController = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppSectionHeader(
                title: 'Đi cùng nhau. Giữ lại cùng nhau.',
                subtitle:
                    '${allPhotos.length} ảnh · ${contributors.length} người góp',
              ),
            ),
            if (state.isHost && album != null)
              AppIconButton(
                icon: KeoIconType.settings,
                tooltip: 'Thiết lập album sau kết thúc',
                variant: AppIconButtonVariant.pale,
                size: Dimens.d44.responsive(),
                onPressed: () => _openPolicySheet(context, album),
              ),
          ],
        ),
        SizedBox(height: Dimens.d12.responsive()),
        AppCallout(
          message: isWritable
              ? 'Đang mở đóng góp ảnh, cảm xúc và bình luận cho album kèo.'
              : (album?.readOnlyReason ?? 'Album chỉ xem lại.'),
          tone: isWritable ? AppCalloutTone.infoGreen : AppCalloutTone.warningPeach,
          icon: isWritable ? KeoIconType.gallery : KeoIconType.lock,
        ),
        if (isWritable) ...[
          SizedBox(height: Dimens.d10.responsive()),
          AppButton(
            label: 'Thêm từ thư viện Kèo',
            leadingIcon: KeoIconType.gallery,
            variant: AppButtonVariant.soft,
            isExpanded: true,
            onPressed: () {
              bloc.add(const RoomMomentLibraryRequested());
              _openAddFromLibrarySheet(context);
            },
          ),
        ],
        if (contributors.isNotEmpty) ...[
          SizedBox(height: Dimens.d14.responsive()),
          AppFilterChips<String>(
            items: [
              const AppFilterChipItem<String>(value: '', label: 'Tất cả'),
              for (final entry in contributors.entries)
                AppFilterChipItem<String>(
                  value: entry.key,
                  label: entry.value,
                  avatarName: entry.value,
                ),
            ],
            selectedValue: state.albumAuthorFilter,
            onSelected: (authorId) =>
                bloc.add(RoomAlbumFiltersChanged(authorId: authorId)),
          ),
        ],
        SizedBox(height: Dimens.d14.responsive()),
        if (filteredPhotos.isEmpty)
          const AppEmptyState(
            icon: KeoIconType.gallery,
            title: 'Tấm ảnh đầu tiên sẽ mở câu chuyện',
            description: 'Chụp từ Home hoặc thêm từ thư viện Kèo của bạn.',
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: Dimens.d8.responsive(),
              crossAxisSpacing: Dimens.d8.responsive(),
            ),
            itemCount: filteredPhotos.length,
            itemBuilder: (context, index) {
              final photo = filteredPhotos[index];

              return PhotoTile.fromPlacement(
                placement: photo,
                onTap: () {
                  bloc.add(RoomPhotoCommentsRequested(placementId: photo.placementId));
                  _openPhotoDetailSheet(context, photo, isWritable);
                },
              );
            },
          ),
        SizedBox(height: Dimens.d24.responsive()),
        AppSectionHeader(
          title: 'Chuyện trong album (${state.albumComments.length})',
          subtitle: 'Cả nhóm đọc được · khác với trả lời riêng theo ảnh.',
        ),
        SizedBox(height: Dimens.d10.responsive()),
        if (state.albumComments.isEmpty)
          Text(
            'Chưa có bình luận. Mở một câu chuyện nhỏ nhé.',
            style: AppTextStyles.sub(color: colors.secondaryTextColor),
          )
        else
          for (final comment in state.albumComments)
            CommentItem(
              authorName: comment.author.displayName,
              authorAvatarUrl: comment.author.avatarUrl,
              text: comment.text,
              canDelete: comment.writtenByMe || state.isHost,
              onDelete: (comment.writtenByMe || state.isHost)
                  ? () => bloc.add(RoomAlbumCommentDeleted(commentId: comment.id))
                  : null,
            ),
        if (isWritable) ...[
          SizedBox(height: Dimens.d12.responsive()),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  title: 'Bình luận chung album',
                  hintText: 'Viết điều bạn muốn chia sẻ với nhóm…',
                  controller: commentController,
                  maxLines: 2,
                ),
              ),
              SizedBox(width: Dimens.d8.responsive()),
              AppIconButton(
                icon: KeoIconType.send,
                tooltip: 'Gửi bình luận',
                variant: AppIconButtonVariant.pale,
                size: Dimens.d48.responsive(),
                onPressed: () {
                  final text = commentController.text.trim();
                  if (text.isEmpty) {
                    return;
                  }
                  bloc.add(RoomAlbumCommentAdded(text: text));
                  commentController.clear();
                },
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _openPolicySheet(BuildContext context, RoomAlbum album) {
    var mode = album.policyMode == AlbumPolicyMode.unknown
        ? AlbumPolicyMode.open
        : album.policyMode;
    final hoursController =
        TextEditingController(text: (album.windowHours ?? 72).toString());

    showKeoBottomSheet<void>(
      context: context,
      title: 'Album sau khi kèo kết thúc',
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppChoiceTile(
                title: 'Chỉ xem lại',
                subtitle: 'Giữ nguyên kỷ niệm, không thêm ảnh, bình luận hoặc cảm xúc mới.',
                selected: mode == AlbumPolicyMode.viewOnly,
                onChanged: (_) => setSheetState(() => mode = AlbumPolicyMode.viewOnly),
              ),
              SizedBox(height: Dimens.d8.responsive()),
              AppChoiceTile(
                title: 'Tiếp tục đóng góp',
                subtitle: 'Mọi người có thể bổ sung cho đến khi bạn đổi thiết lập.',
                selected: mode == AlbumPolicyMode.open,
                onChanged: (_) => setSheetState(() => mode = AlbumPolicyMode.open),
              ),
              SizedBox(height: Dimens.d8.responsive()),
              AppChoiceTile(
                title: 'Đóng góp trong một khoảng thời gian',
                subtitle: 'Hạn tính từ thời điểm kèo kết thúc (1–720 giờ).',
                selected: mode == AlbumPolicyMode.windowed,
                onChanged: (_) => setSheetState(() => mode = AlbumPolicyMode.windowed),
              ),
              if (mode == AlbumPolicyMode.windowed) ...[
                SizedBox(height: Dimens.d12.responsive()),
                AppTextField(
                  title: 'Thời hạn (giờ)',
                  controller: hoursController,
                  keyboardType: TextInputType.number,
                ),
              ],
              SizedBox(height: Dimens.d16.responsive()),
              AppButton(
                label: 'Lưu thiết lập',
                variant: AppButtonVariant.primary,
                isExpanded: true,
                onPressed: () {
                  final hours = mode == AlbumPolicyMode.windowed
                      ? (int.tryParse(hoursController.text.trim()) ?? 72).clamp(1, 720)
                      : null;
                  bloc.add(RoomAlbumPolicyUpdated(mode: mode, windowHours: hours));
                  Navigator.of(sheetContext).maybePop();
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _openAddFromLibrarySheet(BuildContext context) {
    showKeoBottomSheet<void>(
      context: context,
      title: 'Chọn ảnh của bạn trong Kèo',
      child: BlocProvider.value(
        value: bloc,
        child: BlocBuilder<RoomDetailBloc, RoomDetailState>(
          buildWhen: (previous, current) => previous.myMoments != current.myMoments,
          builder: (sheetContext, s) {
            final roomId = s.roomId;
            final available = s.myMoments
                .where(
                  (m) => !m.placements.any(
                    (p) => p.kind == PlacementKind.room && p.roomId == roomId,
                  ),
                )
                .toList(growable: false);

            if (available.isEmpty) {
              return const AppEmptyState(
                icon: KeoIconType.gallery,
                title: 'Chưa có ảnh phù hợp',
                description: 'Ảnh bạn chụp chưa góp vào kèo này sẽ hiện ở đây.',
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: Dimens.d8.responsive(),
                crossAxisSpacing: Dimens.d8.responsive(),
              ),
              itemCount: available.length,
              itemBuilder: (context, index) {
                final moment = available[index];

                return PhotoTile(
                  imageUrl: moment.thumbnailUrl ?? moment.url,
                  onTap: () {
                    bloc.add(RoomMomentAttached(momentId: moment.momentId));
                    Navigator.of(sheetContext).maybePop();
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _openPhotoDetailSheet(
    BuildContext context,
    PhotoPlacement photo,
    bool isWritable,
  ) {
    final commentController = TextEditingController();
    showKeoBottomSheet<void>(
      context: context,
      title: 'Khoảnh khắc trong album nhóm',
      child: BlocProvider.value(
        value: bloc,
        child: BlocBuilder<RoomDetailBloc, RoomDetailState>(
          buildWhen: (previous, current) =>
              previous.albumPhotos != current.albumPhotos ||
              previous.activePhotoComments != current.activePhotoComments,
          builder: (sheetContext, s) {
            final currentPhoto = s.albumPhotos
                    .where((p) => p.placementId == photo.placementId)
                    .firstOrNull ??
                photo;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                MomentPhotoCard(
                  imageUrl: currentPhoto.url,
                  authorName: currentPhoto.author.displayName,
                  authorAvatarUrl: currentPhoto.author.avatarUrl,
                  caption: currentPhoto.caption,
                  isStageStyle: false,
                  reactionBar: ReactionBar(
                    myReaction: currentPhoto.myReaction,
                    enabled: isWritable,
                    onReactionTap: (reaction) {
                      final isRemoving = currentPhoto.myReaction == reaction;
                      bloc.add(
                        RoomPhotoReactionToggled(
                          placementId: currentPhoto.placementId,
                          reaction: reaction,
                          isRemoving: isRemoving,
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: Dimens.d16.responsive()),
                AppSectionHeader(
                  title: 'Bình luận trong nhóm (${s.activePhotoComments.length})',
                ),
                SizedBox(height: Dimens.d8.responsive()),
                for (final comment in s.activePhotoComments)
                  CommentItem(
                    authorName: comment.author.displayName,
                    authorAvatarUrl: comment.author.avatarUrl,
                    text: comment.text,
                    canDelete: comment.writtenByMe || s.isHost,
                    onDelete: (comment.writtenByMe || s.isHost)
                        ? () => bloc.add(
                              RoomPhotoCommentDeleted(
                                placementId: currentPhoto.placementId,
                                commentId: comment.id,
                              ),
                            )
                        : null,
                  ),
                if (isWritable) ...[
                  SizedBox(height: Dimens.d10.responsive()),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: AppTextField(
                          title: 'Bình luận ảnh',
                          controller: commentController,
                        ),
                      ),
                      SizedBox(width: Dimens.d8.responsive()),
                      AppIconButton(
                        icon: KeoIconType.send,
                        tooltip: 'Gửi bình luận',
                        variant: AppIconButtonVariant.pale,
                        size: Dimens.d48.responsive(),
                        onPressed: () {
                          final text = commentController.text.trim();
                          if (text.isEmpty) {
                            return;
                          }
                          bloc.add(
                            RoomPhotoCommentAdded(
                              placementId: currentPhoto.placementId,
                              text: text,
                            ),
                          );
                          commentController.clear();
                        },
                      ),
                    ],
                  ),
                ],
                if (s.isHost) ...[
                  SizedBox(height: Dimens.d14.responsive()),
                  AppButton(
                    label: 'Gỡ ảnh khỏi album',
                    variant: AppButtonVariant.danger,
                    isExpanded: true,
                    onPressed: () {
                      bloc.add(
                        RoomPlacementRemoved(placementId: currentPhoto.placementId),
                      );
                      Navigator.of(sheetContext).maybePop();
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
