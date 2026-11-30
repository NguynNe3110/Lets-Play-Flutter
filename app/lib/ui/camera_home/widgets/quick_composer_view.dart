import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/camera_home_state.dart';

class QuickComposerView extends StatefulWidget {
  const QuickComposerView({
    required this.state,
    required this.onCaptionChanged,
    required this.onRetakePressed,
    required this.onSendPressed,
    required this.onOpenDestinationPressed,
    required this.onQuickFriendToggled,
    required this.onSelectOwnerOnly,
    required this.onSelectAllFriends,
    required this.onKeepDraftPressed,
    super.key,
  });

  final CameraHomeState state;
  final ValueChanged<String> onCaptionChanged;
  final VoidCallback onRetakePressed;
  final VoidCallback onSendPressed;
  final VoidCallback onOpenDestinationPressed;
  final ValueChanged<String> onQuickFriendToggled;
  final VoidCallback onSelectOwnerOnly;
  final VoidCallback onSelectAllFriends;
  final VoidCallback onKeepDraftPressed;

  @override
  State<QuickComposerView> createState() => _QuickComposerViewState();
}

class _QuickComposerViewState extends State<QuickComposerView> {
  late final TextEditingController _captionController;

  @override
  void initState() {
    super.initState();
    _captionController = TextEditingController(text: widget.state.draft?.caption ?? '');
  }

  @override
  void didUpdateWidget(covariant QuickComposerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextCaption = widget.state.draft?.caption ?? '';
    if (_captionController.text != nextCaption) {
      _captionController.text = nextCaption;
      _captionController.selection = TextSelection.collapsed(offset: nextCaption.length);
    }
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final draft = widget.state.draft;
    if (draft == null) {
      return const SizedBox.shrink();
    }

    final destinationLabel = _buildDestinationSummary(widget.state, draft);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Dimens.d16.responsive(),
        Dimens.d12.responsive(),
        Dimens.d16.responsive(),
        Dimens.d32.responsive(),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: widget.onOpenDestinationPressed,
                child: AppPill(
                  label: 'Gửi đến: $destinationLabel',
                  tone: AppPillTone.green,
                  leadingIcon: KeoIconType.send,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.d14.responsive()),
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimens.d28.responsive()),
                border: Border.all(
                  color: colors.lineColor,
                  width: Dimens.d1.responsive(),
                ),
                color: colors.surfaceWhite,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadowColor,
                    blurRadius: Dimens.d24.responsive(),
                    offset: Offset(0, Dimens.d10.responsive()),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    draft.bytes,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    left: Dimens.d14.responsive(),
                    right: Dimens.d14.responsive(),
                    bottom: Dimens.d14.responsive(),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimens.d14.responsive(),
                        vertical: Dimens.d4.responsive(),
                      ),
                      decoration: BoxDecoration(
                        color: colors.photoOverlayColor,
                        borderRadius: BorderRadius.circular(Dimens.d18.responsive()),
                      ),
                      child: TextField(
                        controller: _captionController,
                        maxLength: 280,
                        maxLines: 2,
                        minLines: 1,
                        style: AppTextStyles.body(color: colors.onPrimaryColor),
                        cursorColor: colors.onPrimaryColor,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                          hintText: 'Thêm chú thích ngắn cho khoảnh khắc...',
                          hintStyle: AppTextStyles.body(
                            color: colors.onPrimaryColor.withValues(alpha: 0.72),
                          ),
                        ),
                        onChanged: widget.onCaptionChanged,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.state.uploadStatusMessage.isNotEmpty) ...[
            SizedBox(height: Dimens.d10.responsive()),
            AppPill(
              label: widget.state.uploadStatusMessage,
              tone: AppPillTone.neutral,
            ),
          ],
          if (widget.state.publishErrorMessage.isNotEmpty) ...[
            SizedBox(height: Dimens.d10.responsive()),
            AppCallout(
              message: widget.state.publishErrorMessage,
              tone: AppCalloutTone.warningPeach,
            ),
          ],
          SizedBox(height: Dimens.d18.responsive()),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              AppIconButton(
                icon: KeoIconType.close,
                variant: AppIconButtonVariant.surface,
                size: Dimens.d52.responsive(),
                tooltip: 'Chụp lại',
                onPressed: widget.state.isUploading ? null : widget.onRetakePressed,
              ),
              GestureDetector(
                onTap: widget.state.isUploading ? null : widget.onSendPressed,
                child: Container(
                  width: Dimens.d76.responsive(),
                  height: Dimens.d76.responsive(),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.state.isUploading
                        ? colors.tertiaryTextColor
                        : colors.primaryColor,
                    boxShadow: [
                      BoxShadow(
                        color: colors.primaryColor.withValues(alpha: 0.3),
                        blurRadius: Dimens.d16.responsive(),
                        offset: Offset(0, Dimens.d6.responsive()),
                      ),
                    ],
                  ),
                  child: Center(
                    child: widget.state.isUploading
                        ? SizedBox(
                            width: Dimens.d24.responsive(),
                            height: Dimens.d24.responsive(),
                            child: CircularProgressIndicator(
                              strokeWidth: Dimens.d2.responsive(),
                              color: colors.onPrimaryColor,
                            ),
                          )
                        : KeoIcon(
                            widget.state.publishErrorMessage.isNotEmpty
                                ? KeoIconType.refresh
                                : KeoIconType.send,
                            size: Dimens.d28.responsive(),
                            color: colors.onPrimaryColor,
                          ),
                  ),
                ),
              ),
              AppIconButton(
                icon: KeoIconType.settings,
                variant: AppIconButtonVariant.surface,
                size: Dimens.d52.responsive(),
                tooltip: 'Chọn nơi đăng',
                onPressed: widget.state.isUploading ? null : widget.onOpenDestinationPressed,
              ),
            ],
          ),
          SizedBox(height: Dimens.d16.responsive()),
          _buildQuickRecipientStrip(draft),
          SizedBox(height: Dimens.d10.responsive()),
          AppButton(
            label: 'Giữ nháp và để sau',
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: widget.state.isUploading ? null : widget.onKeepDraftPressed,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickRecipientStrip(CaptureDraftState draft) {
    final isOwner = draft.personalEnabled && draft.audienceMode == PersonalAudienceMode.owner;
    final isAll =
        draft.personalEnabled && draft.audienceMode == PersonalAudienceMode.allFriendsSnapshot;

    return SizedBox(
      height: Dimens.d40.responsive(),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _RecipientChip(
            label: 'Chỉ mình tôi',
            isSelected: isOwner,
            onTap: widget.onSelectOwnerOnly,
          ),
          SizedBox(width: Dimens.d8.responsive()),
          _RecipientChip(
            label: 'Tất cả bạn bè',
            isSelected: isAll,
            onTap: widget.onSelectAllFriends,
          ),
          for (final friend in widget.state.friends) ...[
            SizedBox(width: Dimens.d8.responsive()),
            _RecipientChip(
              label: friend.displayName,
              isSelected: draft.personalEnabled &&
                  draft.audienceMode == PersonalAudienceMode.selectedFriends &&
                  draft.selectedFriendIds.contains(friend.accountId),
              onTap: () => widget.onQuickFriendToggled(friend.accountId),
            ),
          ],
        ],
      ),
    );
  }

  String _buildDestinationSummary(CameraHomeState state, CaptureDraftState draft) {
    final parts = <String>[];
    if (draft.personalEnabled) {
      switch (draft.audienceMode) {
        case PersonalAudienceMode.owner:
          parts.add('Chỉ mình tôi');
        case PersonalAudienceMode.allFriendsSnapshot:
          parts.add('Tất cả bạn bè');
        case PersonalAudienceMode.selectedFriends:
          parts.add('${draft.selectedFriendIds.length} bạn');
        case PersonalAudienceMode.unknown:
          parts.add('Cá nhân');
      }
    }
    if (draft.roomId != null && draft.roomId!.isNotEmpty) {
      final matched = state.myRooms.where((r) => r.roomId == draft.roomId).toList();
      parts.add(matched.isNotEmpty ? matched.first.name : 'Phòng');
    }
    if (parts.isEmpty) {
      return 'Chưa chọn nơi đăng';
    }

    return parts.join(' + ');
  }
}

class _RecipientChip extends StatelessWidget {
  const _RecipientChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.d14.responsive(),
          vertical: Dimens.d8.responsive(),
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.primaryColor : colors.surfaceWhite,
          borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
          border: Border.all(
            color: isSelected ? colors.primaryColor : colors.lineColor,
            width: Dimens.d1.responsive(),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.subStrong(
              color: isSelected ? colors.onPrimaryColor : colors.primaryTextColor,
            ),
          ),
        ),
      ),
    );
  }
}
