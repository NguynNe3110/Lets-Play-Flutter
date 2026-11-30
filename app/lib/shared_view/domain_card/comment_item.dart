import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

class CommentItem extends StatelessWidget {
  const CommentItem({
    required this.authorName,
    required this.text,
    this.authorAvatarUrl,
    this.timeLabel,
    this.canDelete = false,
    this.onDelete,
    this.showDivider = true,
    super.key,
  });

  factory CommentItem.fromPhotoComment({
    required PhotoComment comment,
    String? timeLabel,
    bool canDelete = false,
    VoidCallback? onDelete,
    bool showDivider = true,
    Key? key,
  }) {
    return CommentItem(
      key: key,
      authorName: comment.author.displayName.isEmpty
          ? 'Thành viên'
          : comment.author.displayName,
      authorAvatarUrl: comment.author.avatarUrl,
      text: comment.text,
      timeLabel: timeLabel,
      canDelete: canDelete || comment.writtenByMe,
      onDelete: onDelete,
      showDivider: showDivider,
    );
  }

  final String authorName;
  final String? authorAvatarUrl;
  final String text;
  final String? timeLabel;
  final bool canDelete;
  final VoidCallback? onDelete;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: Dimens.d14.responsive()),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(
                name: authorName,
                imageUrl: authorAvatarUrl,
                size: AppAvatarSize.small,
              ),
              SizedBox(width: Dimens.d10.responsive()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            authorName,
                            style: AppTextStyles.tinyStrong(
                              color: colors.primaryTextColor,
                            ),
                          ),
                        ),
                        if (canDelete && onDelete != null)
                          AppIconButton(
                            icon: KeoIconType.trash,
                            tooltip: 'Xóa bình luận',
                            size: Dimens.d32.responsive(),
                            iconSize: Dimens.d14.responsive(),
                            onPressed: onDelete,
                          ),
                      ],
                    ),
                    SizedBox(height: Dimens.d4.responsive()),
                    Text(
                      text,
                      style: AppTextStyles.button(color: colors.primaryTextColor)
                          .copyWith(fontWeight: FontWeight.w400),
                    ),
                    if (timeLabel != null && timeLabel!.isNotEmpty) ...[
                      SizedBox(height: Dimens.d6.responsive()),
                      Text(
                        timeLabel!,
                        style: AppTextStyles.micro(
                          color: colors.secondaryTextColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: colors.lineColor,
          ),
      ],
    );
  }
}

class CommentComposerBar extends StatelessWidget {
  const CommentComposerBar({
    required this.onSend,
    this.controller,
    this.hintText = 'Viết điều bạn muốn chia sẻ với nhóm…',
    this.isSending = false,
    super.key,
  });

  final TextEditingController? controller;
  final String hintText;
  final bool isSending;
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final inputRadius = BorderRadius.circular(Dimens.d24.responsive());

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 4,
            style: AppTextStyles.sub(color: colors.primaryTextColor),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTextStyles.sub(color: colors.secondaryTextColor),
              filled: true,
              fillColor: colors.paleGreenColor,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: Dimens.d16.responsive(),
                vertical: Dimens.d12.responsive(),
              ),
              border: OutlineInputBorder(
                borderRadius: inputRadius,
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: inputRadius,
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: inputRadius,
                borderSide: BorderSide(color: colors.primaryColor, width: 1.5),
              ),
            ),
          ),
        ),
        SizedBox(width: Dimens.d8.responsive()),
        Material(
          color: colors.primaryColor,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: isSending ? null : onSend,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: Dimens.d48.responsive(),
              height: Dimens.d48.responsive(),
              child: Center(
                child: isSending
                    ? SizedBox(
                        width: Dimens.d18.responsive(),
                        height: Dimens.d18.responsive(),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.onPrimaryColor,
                          ),
                        ),
                      )
                    : KeoIcon(
                        KeoIconType.send,
                        size: Dimens.d18.responsive(),
                        color: colors.onPrimaryColor,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
