import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

class ReactionBar extends StatelessWidget {
  const ReactionBar({
    this.counts = const <PhotoReaction, int>{},
    this.myReaction,
    this.compact = false,
    this.enabled = true,
    this.onReactionTap,
    super.key,
  });

  final Map<PhotoReaction, int> counts;
  final PhotoReaction? myReaction;
  final bool compact;
  final bool enabled;
  final ValueChanged<PhotoReaction>? onReactionTap;

  static const _compactOrder = [
    PhotoReaction.heart,
    PhotoReaction.fire,
    PhotoReaction.laugh,
  ];

  static const _fullOrder = [
    PhotoReaction.heart,
    PhotoReaction.laugh,
    PhotoReaction.wow,
    PhotoReaction.fire,
    PhotoReaction.sad,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final items = compact ? _compactOrder : _fullOrder;

    return Wrap(
      spacing: compact ? Dimens.d2.responsive() : Dimens.d5.responsive(),
      runSpacing: Dimens.d4.responsive(),
      children: items.map((reaction) {
        final isMine = myReaction == reaction;
        final count = counts[reaction] ?? 0;
        final canTap = enabled || isMine;

        return Semantics(
          button: true,
          selected: isMine,
          label: '${_labelFor(reaction)}${count > 0 ? ', $count' : ''}',
          child: Opacity(
            opacity: canTap ? 1 : 0.45,
            child: Material(
              color: isMine
                  ? colors.reactionMineBackground
                  : (compact ? Colors.transparent : colors.paleGreenColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimens.d50.responsive()),
                side: BorderSide(
                  color: isMine ? colors.reactionMineBorder : Colors.transparent,
                  width: 1,
                ),
              ),
              child: InkWell(
                onTap: canTap && onReactionTap != null
                    ? () => onReactionTap!(reaction)
                    : null,
                borderRadius: BorderRadius.circular(Dimens.d50.responsive()),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: Dimens.d36.responsive(),
                    minHeight: Dimens.d40.responsive(),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimens.d6.responsive(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _emojiFor(reaction),
                          style: AppTextStyles.body().copyWith(
                            fontSize: compact
                                ? Dimens.d19.responsive()
                                : Dimens.d18.responsive(),
                            height: 1.1,
                          ),
                        ),
                        if (count > 0) ...[
                          SizedBox(width: Dimens.d4.responsive()),
                          Text(
                            '$count',
                            style: AppTextStyles.micro(
                              color: isMine
                                  ? colors.primaryColor
                                  : colors.secondaryTextColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }

  static String _emojiFor(PhotoReaction reaction) {
    switch (reaction) {
      case PhotoReaction.heart:
        return '❤️';
      case PhotoReaction.laugh:
        return '😂';
      case PhotoReaction.wow:
        return '😮';
      case PhotoReaction.fire:
        return '🔥';
      case PhotoReaction.sad:
        return '😢';
      case PhotoReaction.unknown:
        return '❤️';
    }
  }

  static String _labelFor(PhotoReaction reaction) {
    switch (reaction) {
      case PhotoReaction.heart:
        return 'Yêu thích';
      case PhotoReaction.laugh:
        return 'Vui';
      case PhotoReaction.wow:
        return 'Ngạc nhiên';
      case PhotoReaction.fire:
        return 'Tuyệt quá';
      case PhotoReaction.sad:
        return 'Buồn';
      case PhotoReaction.unknown:
        return 'Cảm xúc';
    }
  }
}

class HistoryReplyBar extends StatelessWidget {
  const HistoryReplyBar({
    this.promptLabel = 'Gửi lời nhắn…',
    this.isOwnPhoto = false,
    this.counts = const <PhotoReaction, int>{},
    this.myReaction,
    this.enabled = true,
    this.onPromptTap,
    this.onReactionTap,
    super.key,
  });

  final String promptLabel;
  final bool isOwnPhoto;
  final Map<PhotoReaction, int> counts;
  final PhotoReaction? myReaction;
  final bool enabled;
  final VoidCallback? onPromptTap;
  final ValueChanged<PhotoReaction>? onReactionTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        Dimens.d16.responsive(),
        Dimens.d4.responsive(),
        Dimens.d8.responsive(),
        Dimens.d4.responsive(),
      ),
      decoration: BoxDecoration(
        color: colors.paleGreenColor,
        borderRadius: BorderRadius.circular(Dimens.d32.responsive()),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onPromptTap,
              borderRadius: BorderRadius.circular(Dimens.d24.responsive()),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: Dimens.d44.responsive()),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isOwnPhoto ? 'Ảnh của bạn' : promptLabel,
                        style: AppTextStyles.button(
                          color: isOwnPhoto
                              ? colors.primaryColor
                              : colors.secondaryTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: Dimens.d6.responsive()),
                    KeoIcon(
                      isOwnPhoto ? KeoIconType.more : KeoIconType.chat,
                      size: Dimens.d18.responsive(),
                      color: isOwnPhoto
                          ? colors.primaryColor
                          : colors.secondaryTextColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: Dimens.d6.responsive()),
          ReactionBar(
            counts: counts,
            myReaction: myReaction,
            compact: true,
            enabled: enabled,
            onReactionTap: onReactionTap,
          ),
        ],
      ),
    );
  }
}
