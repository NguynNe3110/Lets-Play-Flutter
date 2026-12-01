import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app.dart';
import '../bloc/room_detail_bloc.dart';
import '../bloc/room_detail_event.dart';
import '../bloc/room_detail_state.dart';

class RoomAlbumTab extends StatefulWidget {
  const RoomAlbumTab({required this.state, required this.bloc, super.key});
  final RoomDetailState state;
  final RoomDetailBloc bloc;
  @override
  State<RoomAlbumTab> createState() => _RoomAlbumTabState();
}

class _RoomAlbumTabState extends State<RoomAlbumTab> {
  RoomDetailState get state => widget.state;
  RoomDetailBloc get bloc => widget.bloc;
  final _pages = PageController();
  final _commentController = TextEditingController();
  final _commentsScroll = ScrollController();
  bool _grid = false;
  String? _selectedId;
  final _seenComments = <String>{};
  bool _discussionOpen = false;

  List<PhotoPlacement> get _photos => state.albumPhotos
      .where(
        (photo) =>
            (state.albumAuthorFilter.isEmpty || photo.author.id == state.albumAuthorFilter) &&
            (state.albumMonthFilter.isEmpty || _month(photo.createdAt) == state.albumMonthFilter),
      )
      .toList(growable: false);

  String _month(DateTime? date) =>
      date == null ? '' : '${date.year}-${date.month.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _syncSelection();
  }

  @override
  void didUpdateWidget(covariant RoomAlbumTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_discussionOpen) {
      _seenComments.addAll(state.albumComments.map((c) => c.id));
    }
    if (oldWidget.state.albumPhotos != state.albumPhotos ||
        oldWidget.state.albumAuthorFilter != state.albumAuthorFilter ||
        oldWidget.state.albumMonthFilter != state.albumMonthFilter) {
      _syncSelection();
    }
  }

  void _syncSelection() {
    final photos = _photos;
    final index = photos.indexWhere((p) => p.placementId == _selectedId);
    final next = index < 0 ? photos.firstOrNull : photos[index];
    if (_selectedId != next?.placementId) {
      _selectedId = next?.placementId;
      _commentController.clear();
      _requestComments(next);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pages.hasClients || photos.isEmpty) {
        return;
      }
      final target = index < 0 ? 0 : index;
      if ((_pages.page ?? 0).round() != target) {
        _pages.jumpToPage(target);
      }
    });
  }

  void _requestComments(PhotoPlacement? photo) {
    if (photo != null) {
      bloc.add(RoomPhotoCommentsRequested(placementId: photo.placementId));
    }
  }

  void _select(int index) {
    final photos = _photos;
    if (index < 0 || index >= photos.length) {
      return;
    }
    final photo = photos[index];
    if (_selectedId == photo.placementId) {
      return;
    }
    setState(() {
      _selectedId = photo.placementId;
      _commentController.clear();
    });
    if (_commentsScroll.hasClients) {
      _commentsScroll.jumpTo(0);
    }
    _requestComments(photo);
  }

  @override
  void dispose() {
    _pages.dispose();
    _commentController.dispose();
    _commentsScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final photos = _photos;
    final photo = photos.where((p) => p.placementId == _selectedId).firstOrNull;
    final isWritable = state.album?.effectiveWriteState == AlbumWriteState.open;
    final contributors = {
      for (final photo in state.albumPhotos) photo.author.id: photo.author.displayName,
    };
    final unread = state.albumComments.where((c) => !_seenComments.contains(c.id)).length;
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              Dimens.d20.responsive(),
              0,
              Dimens.d20.responsive(),
              Dimens.d100.responsive(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: contributors.containsKey(state.albumAuthorFilter)
                              ? state.albumAuthorFilter
                              : '',
                          isExpanded: true,
                          style: AppTextStyles.tiny(color: colors.primaryTextColor),
                          items: [
                            const DropdownMenuItem(value: '', child: Text('Mọi người')),
                            for (final entry in contributors.entries)
                              if (entry.key.isNotEmpty)
                                DropdownMenuItem(
                                  value: entry.key,
                                  child: Text(entry.value, overflow: TextOverflow.ellipsis),
                                ),
                          ],
                          onChanged: (value) => bloc.add(
                            RoomAlbumFiltersChanged(
                              authorId: value ?? '',
                              month: state.albumMonthFilter,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isWritable)
                      AppIconButton(
                        icon: KeoIconType.camera,
                        tooltip: 'Chụp ảnh',
                        onPressed: () {
                          bloc.navigator.popUntilRoot(useRootNavigator: true);
                          bloc.navigator.navigateToBottomTab(0);
                        },
                      ),
                    AppIconButton(
                      icon: KeoIconType.clock,
                      tooltip: 'Lọc theo tháng',
                      onPressed: () => _openMonthFilter(context),
                    ),
                    AppIconButton(
                      icon: _grid ? KeoIconType.gallery : KeoIconType.grid,
                      tooltip: _grid ? 'Xem ảnh xếp chồng' : 'Xem lưới ảnh',
                      onPressed: () {
                        if (_grid) {
                          _showDeck();
                        } else {
                          setState(() => _grid = true);
                        }
                      },
                    ),
                    if (state.isHost && state.album != null)
                      AppIconButton(
                        icon: KeoIconType.settings,
                        tooltip: 'Thiết lập album',
                        onPressed: () => _openPolicySheet(context, state.album!),
                      ),
                  ],
                ),
                if (!isWritable) ...[
                  AppCallout(
                    message: state.album?.readOnlyReason ?? 'Album chỉ xem lại.',
                    tone: AppCalloutTone.warningPeach,
                    icon: KeoIconType.lock,
                  ),
                  SizedBox(height: Dimens.d12.responsive()),
                ],
                if (photos.isEmpty)
                  const AppEmptyState(
                    icon: KeoIconType.gallery,
                    title: 'Chưa có ảnh ở đây',
                    description: 'Thử đổi bộ lọc hoặc thêm ảnh từ thư viện Kèo.',
                  )
                else if (_grid)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: Dimens.d8.responsive(),
                      crossAxisSpacing: Dimens.d8.responsive(),
                    ),
                    itemCount: photos.length,
                    itemBuilder: (context, index) => PhotoTile.fromPlacement(
                      placement: photos[index],
                      showFooterInfo: false,
                      onTap: () {
                        _showDeck(index: index);
                      },
                    ),
                  )
                else if (photo != null) ...[
                  _buildDeck(photos, isWritable),
                  SizedBox(height: Dimens.d12.responsive()),
                  Row(
                    children: [
                      AppAvatar(
                        name: photo.author.displayName,
                        imageUrl: photo.author.avatarUrl,
                        size: AppAvatarSize.small,
                      ),
                      SizedBox(width: Dimens.d8.responsive()),
                      Expanded(
                        child: Text(photo.author.displayName, style: AppTextStyles.subStrong()),
                      ),
                      AppIconButton(
                        icon: KeoIconType.back,
                        tooltip: 'Ảnh trước',
                        onPressed: photos.indexOf(photo) > 0 ? () => _step(-1) : null,
                      ),
                      Text(
                        '${photos.indexOf(photo) + 1} / ${photos.length}',
                        style: AppTextStyles.tiny(),
                      ),
                      AppIconButton(
                        icon: KeoIconType.arrow,
                        tooltip: 'Ảnh tiếp theo',
                        onPressed: photos.indexOf(photo) < photos.length - 1
                            ? () => _step(1)
                            : null,
                      ),
                    ],
                  ),
                  ReactionBar(
                    myReaction: photo.myReaction,
                    enabled: isWritable,
                    onReactionTap: (reaction) => bloc.add(
                      RoomPhotoReactionToggled(
                        placementId: photo.placementId,
                        reaction: reaction,
                        isRemoving: photo.myReaction == reaction,
                      ),
                    ),
                  ),
                  SizedBox(height: Dimens.d10.responsive()),
                  _buildInlineComments(photo, isWritable),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          right: Dimens.d20.responsive(),
          bottom: Dimens.d16.responsive(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: FloatingActionButton.small(
                  heroTag: 'album-discussion',
                  tooltip: 'Thảo luận chung album',
                  backgroundColor: colors.paperColor,
                  foregroundColor: colors.primaryColor,
                  onPressed: () => _openDiscussion(context),
                  child: const KeoIcon(KeoIconType.chat),
                ),
              ),
              if (isWritable) ...[
                SizedBox(width: Dimens.d12.responsive()),
                FloatingActionButton(
                  heroTag: 'album-library',
                  tooltip: 'Thêm ảnh từ thư viện',
                  backgroundColor: colors.primaryColor,
                  foregroundColor: colors.onPrimaryColor,
                  onPressed: () {
                    bloc.add(const RoomMomentLibraryRequested());
                    _openAddFromLibrarySheet(context);
                  },
                  child: const KeoIcon(KeoIconType.plus),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showDeck({int? index}) {
    if (index != null) {
      _select(index);
    }
    setState(() => _grid = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pages.hasClients) {
        return;
      }
      final selected = _photos.indexWhere((p) => p.placementId == _selectedId);
      if (selected >= 0) {
        _pages.jumpToPage(selected);
      }
    });
  }

  void _step(int delta) {
    final index = _photos.indexWhere((p) => p.placementId == _selectedId) + delta;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  // Match albumCardStyle in the approved prototype. Only nearby cards are built.
  double _deckDepth(double position) => position < -.5 ? 5 : 40 - position.abs() * 10;

  double _deckOpacity(double position) {
    if (position < 0) {
      return (1 + position.clamp(-1.4, 0) * .85).clamp(0, 1);
    }
    if (position <= 1) {
      return 1 - position * .08;
    }
    return (.92 - (position - 1) * .48).clamp(0, 1);
  }

  Matrix4 _deckTransform(double position, double width) {
    final distance = position.abs().clamp(0.0, 1.4).toDouble();
    final x = position < 0
        ? position * width * .91
        : position <= 1
        ? position * 24
        : 24 + (position - 1) * 18;
    final y = position < 0
        ? distance * 6
        : position <= 1
        ? position * 4
        : 4 + (position - 1) * 5;
    final scale = position < 0
        ? 1 - distance * .06
        : position <= 1
        ? 1 - position * .075
        : (.925 - (position - 1) * .065).clamp(.82, 1.0);
    final degrees = position < 0
        ? position * 7
        : position <= 1
        ? position * 2.2
        : 2.2 + (position - 1) * 1.8;
    return Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..rotateZ(degrees * .017453292519943295);
  }

  Widget _buildDeck(List<PhotoPlacement> photos, bool writable) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d12.responsive(),
        vertical: Dimens.d10.responsive(),
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _pages,
                    builder: (context, _) {
                      final page = _pages.hasClients && _pages.position.hasContentDimensions
                          ? _pages.page ?? 0
                          : _photos.indexWhere((p) => p.placementId == _selectedId).toDouble();
                      final indices =
                          List.generate(
                              4,
                              (offset) => page.floor() - 1 + offset,
                            ).where((i) => i >= 0 && i < photos.length).toList()
                            ..sort((a, b) => _deckDepth(a - page).compareTo(_deckDepth(b - page)));
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final i in indices)
                            Positioned.fill(
                              child: ExcludeSemantics(
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: _deckTransform(i - page, constraints.maxWidth),
                                  child: Opacity(
                                    opacity: _deckOpacity(i - page),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        PhotoTile(
                                          imageUrl: photos[i].url,
                                          showFooterInfo: false,
                                          borderRadius: Dimens.d26.responsive(),
                                        ),
                                        if (photos[i].caption?.isNotEmpty == true)
                                          Positioned(
                                            left: Dimens.d12.responsive(),
                                            right: Dimens.d12.responsive(),
                                            bottom: Dimens.d12.responsive(),
                                            child: Container(
                                              padding: EdgeInsets.all(Dimens.d10.responsive()),
                                              decoration: BoxDecoration(
                                                color: AppColors.of(context).photoOverlayColor,
                                                borderRadius: BorderRadius.circular(
                                                  Dimens.d14.responsive(),
                                                ),
                                              ),
                                              child: Text(
                                                photos[i].caption!,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTextStyles.tiny(
                                                  color: AppColors.of(context).onPrimaryColor,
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
                        ],
                      );
                    },
                  ),
                ),
                PageView.builder(
                  controller: _pages,
                  itemCount: photos.length,
                  onPageChanged: _select,
                  itemBuilder: (context, i) => Semantics(
                    label: 'Ảnh ${i + 1} trên ${photos.length}',
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _openPhotoDetailSheet(context, photos[i], writable),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInlineComments(PhotoPlacement photo, bool writable) {
    final active = state.activePhotoPlacementId == photo.placementId;
    final comments = active ? state.activePhotoComments : const <PhotoComment>[];
    return AppCard(
      padding: EdgeInsets.all(Dimens.d12.responsive()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Bình luận ảnh (${photo.commentCount})', style: AppTextStyles.tinyStrong()),
          SizedBox(height: Dimens.d8.responsive()),
          SizedBox(
            height: Dimens.d128.responsive(),
            child: !active || state.isLoadingPhotoComments
                ? const Center(child: CircularProgressIndicator())
                : comments.isEmpty
                ? Center(
                    child: Text(
                      'Chưa có bình luận. Viết một lời nhé.',
                      style: AppTextStyles.tiny(),
                    ),
                  )
                : ListView(
                    controller: _commentsScroll,
                    children: [
                      for (final comment in comments)
                        CommentItem(
                          authorName: comment.author.displayName,
                          authorAvatarUrl: comment.author.avatarUrl,
                          text: comment.text,
                          canDelete: comment.writtenByMe || state.isHost,
                          onDelete: comment.writtenByMe || state.isHost
                              ? () => bloc.add(
                                  RoomPhotoCommentDeleted(
                                    placementId: photo.placementId,
                                    commentId: comment.id,
                                  ),
                                )
                              : null,
                        ),
                    ],
                  ),
          ),
          if (writable)
            Row(
              children: [
                Expanded(
                  child: AppTextField(hintText: 'Viết bình luận…', controller: _commentController),
                ),
                AppIconButton(
                  icon: KeoIconType.send,
                  tooltip: 'Gửi bình luận ảnh',
                  onPressed: state.isSubmitting
                      ? null
                      : () {
                          final text = _commentController.text.trim();
                          if (text.isEmpty) {
                            return;
                          }
                          bloc.add(
                            RoomPhotoCommentAdded(placementId: photo.placementId, text: text),
                          );
                          _commentController.clear();
                        },
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _openMonthFilter(BuildContext context) {
    final months =
        state.albumPhotos
            .map((p) => _month(p.createdAt))
            .where((m) => m.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    showKeoBottomSheet<void>(
      context: context,
      title: 'Tháng trong album',
      child: Column(
        children: [
          for (final month in ['', ...months])
            ListTile(
              title: Text(month.isEmpty ? 'Tất cả các tháng' : month),
              trailing: state.albumMonthFilter == month ? const KeoIcon(KeoIconType.check) : null,
              onTap: () {
                bloc.add(RoomAlbumFiltersChanged(authorId: state.albumAuthorFilter, month: month));
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
        ],
      ),
    );
  }

  Future<void> _openDiscussion(BuildContext context) async {
    final controller = TextEditingController();
    setState(() {
      _discussionOpen = true;
      _seenComments.addAll(state.albumComments.map((c) => c.id));
    });
    await showKeoBottomSheet<void>(
      context: context,
      title: 'Thảo luận chung album',
      child: BlocBuilder<RoomDetailBloc, RoomDetailState>(
        bloc: bloc,
        builder: (context, current) {
          final writable = current.album?.effectiveWriteState == AlbumWriteState.open;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (current.albumComments.isEmpty)
                const Text('Chưa có thảo luận. Mở một câu chuyện nhỏ nhé.'),
              for (final comment in current.albumComments)
                CommentItem(
                  authorName: comment.author.displayName,
                  authorAvatarUrl: comment.author.avatarUrl,
                  text: comment.text,
                  canDelete: comment.writtenByMe || current.isHost,
                  onDelete: comment.writtenByMe || current.isHost
                      ? () => bloc.add(RoomAlbumCommentDeleted(commentId: comment.id))
                      : null,
                ),
              if (writable)
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(hintText: 'Chia sẻ với cả nhóm…', controller: controller),
                    ),
                    AppIconButton(
                      icon: KeoIconType.send,
                      tooltip: 'Gửi thảo luận',
                      onPressed: current.isSubmitting
                          ? null
                          : () {
                              final text = controller.text.trim();
                              if (text.isEmpty) {
                                return;
                              }
                              bloc.add(RoomAlbumCommentAdded(text: text));
                              controller.clear();
                            },
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
    controller.dispose();
    if (mounted) {
      setState(() => _discussionOpen = false);
    }
  }

  Future<void> _openPolicySheet(BuildContext context, RoomAlbum album) async {
    var mode = album.policyMode == AlbumPolicyMode.unknown
        ? AlbumPolicyMode.open
        : album.policyMode;
    final hoursController = TextEditingController(text: (album.windowHours ?? 72).toString());

    await showKeoBottomSheet<void>(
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
    hoursController.dispose();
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
                  (m) =>
                      !m.placements.any((p) => p.kind == PlacementKind.room && p.roomId == roomId),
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

  Future<void> _openPhotoDetailSheet(
    BuildContext context,
    PhotoPlacement photo,
    bool isWritable,
  ) async {
    final commentController = TextEditingController();
    bloc.add(RoomPhotoCommentsRequested(placementId: photo.placementId));
    await showKeoBottomSheet<void>(
      context: context,
      title: 'Khoảnh khắc trong album nhóm',
      child: BlocProvider.value(
        value: bloc,
        child: BlocBuilder<RoomDetailBloc, RoomDetailState>(
          buildWhen: (previous, current) =>
              previous.albumPhotos != current.albumPhotos ||
              previous.activePhotoComments != current.activePhotoComments ||
              previous.activePhotoPlacementId != current.activePhotoPlacementId ||
              previous.isLoadingPhotoComments != current.isLoadingPhotoComments,
          builder: (sheetContext, s) {
            final currentPhoto =
                s.albumPhotos.where((p) => p.placementId == photo.placementId).firstOrNull ?? photo;
            final comments = s.activePhotoPlacementId == photo.placementId
                ? s.activePhotoComments
                : const <PhotoComment>[];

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
                AppSectionHeader(title: 'Bình luận trong nhóm (${comments.length})'),
                SizedBox(height: Dimens.d8.responsive()),
                for (final comment in comments)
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
                        child: AppTextField(title: 'Bình luận ảnh', controller: commentController),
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
                      bloc.add(RoomPlacementRemoved(placementId: currentPhoto.placementId));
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
    commentController.dispose();
  }
}
