import 'package:cached_network_image/cached_network_image.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

class RoomCard extends StatelessWidget {
  const RoomCard({
    required this.title,
    required this.statusLabel,
    required this.memberCount,
    this.statusTone = AppPillTone.darkOverlay,
    this.region,
    this.scheduleText,
    this.coverImageUrl,
    this.memberAvatars = const <AppAvatarItem>[],
    this.footerTrailingText,
    this.inviteCode,
    this.onTap,
    super.key,
  });

  factory RoomCard.fromAccountRoom({
    required AccountRoom room,
    List<AppAvatarItem> memberAvatars = const <AppAvatarItem>[],
    String? coverImageUrl,
    String? footerTrailingText,
    VoidCallback? onTap,
    Key? key,
  }) {
    final scheduleParts = <String>[
      if (room.eventDate != null && room.eventDate!.isNotEmpty) room.eventDate!,
      if (room.eventTime != null && room.eventTime!.isNotEmpty) room.eventTime!,
    ];

    return RoomCard(
      key: key,
      title: room.name.isEmpty ? 'Kèo chưa đặt tên' : room.name,
      statusLabel: mapRoomStatusLabel(status: room.status, phase: room.phase),
      statusTone: mapRoomStatusTone(status: room.status),
      memberCount: room.memberCount,
      region: room.region,
      scheduleText: scheduleParts.isEmpty ? null : scheduleParts.join(' · '),
      coverImageUrl: coverImageUrl,
      memberAvatars: memberAvatars,
      footerTrailingText: footerTrailingText,
      inviteCode: room.inviteCode,
      onTap: onTap,
    );
  }

  factory RoomCard.fromRoomPreview({
    required RoomPreview preview,
    String? coverImageUrl,
    VoidCallback? onTap,
    Key? key,
  }) {
    final scheduleParts = <String>[
      if (preview.eventDate != null && preview.eventDate!.isNotEmpty) preview.eventDate!,
      if (preview.eventTime != null && preview.eventTime!.isNotEmpty) preview.eventTime!,
    ];

    return RoomCard(
      key: key,
      title: preview.name.isEmpty ? 'Phòng chưa có tên' : preview.name,
      statusLabel: mapRoomStatusLabel(status: preview.status, phase: preview.phase),
      statusTone: mapRoomStatusTone(status: preview.status),
      memberCount: preview.memberCount,
      region: preview.region,
      scheduleText: scheduleParts.isEmpty ? null : scheduleParts.join(' · '),
      coverImageUrl: coverImageUrl,
      inviteCode: preview.inviteCode,
      onTap: onTap,
    );
  }

  final String title;
  final String statusLabel;
  final AppPillTone statusTone;
  final int memberCount;
  final String? region;
  final String? scheduleText;
  final String? coverImageUrl;
  final List<AppAvatarItem> memberAvatars;
  final String? footerTrailingText;
  final String? inviteCode;
  final VoidCallback? onTap;

  static String mapRoomStatusLabel({
    required RoomStatus status,
    required RoomPhase phase,
  }) {
    if (status == RoomStatus.ended) {
      return 'Đã kết thúc';
    }
    if (status == RoomStatus.cancelled) {
      return 'Đã hủy';
    }
    switch (phase) {
      case RoomPhase.finalized:
        return 'Đã chốt lịch';
      case RoomPhase.voting:
        return 'Đang bình chọn';
      case RoomPhase.collecting:
      case RoomPhase.ideas:
      case RoomPhase.unknown:
        return 'Đang lên kèo';
    }
  }

  static AppPillTone mapRoomStatusTone({required RoomStatus status}) {
    if (status == RoomStatus.cancelled) {
      return AppPillTone.orange;
    }

    return AppPillTone.darkOverlay;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = Dimens.d26.responsive();
    final locationLabel = (region != null && region!.isNotEmpty)
        ? region!
        : 'Chưa chọn địa điểm';
    final timeLabel = (scheduleText != null && scheduleText!.isNotEmpty)
        ? scheduleText!
        : 'Chưa chốt giờ';

    return Material(
      color: colors.paperColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: colors.lineColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: Dimens.d156.responsive(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _RoomCoverArt(imageUrl: coverImageUrl),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.4, 1.0],
                          colors: [
                            Colors.transparent,
                            colors.photoOverlayColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: Dimens.d13.responsive(),
                    left: Dimens.d14.responsive(),
                    child: AppPill(
                      label: statusLabel,
                      tone: statusTone,
                    ),
                  ),
                  Positioned(
                    right: Dimens.d15.responsive(),
                    bottom: Dimens.d12.responsive(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KeoIcon(
                          KeoIconType.users,
                          size: Dimens.d14.responsive(),
                          color: colors.onPrimaryColor,
                        ),
                        SizedBox(width: Dimens.d5.responsive()),
                        Text(
                          '$memberCount',
                          style: AppTextStyles.micro(color: colors.onPrimaryColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(Dimens.d16.responsive()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.h2(color: colors.primaryTextColor),
                  ),
                  SizedBox(height: Dimens.d6.responsive()),
                  Row(
                    children: [
                      KeoIcon(
                        KeoIconType.pin,
                        size: Dimens.d13.responsive(),
                        color: colors.secondaryTextColor,
                      ),
                      SizedBox(width: Dimens.d5.responsive()),
                      Expanded(
                        child: Text(
                          '$locationLabel · $timeLabel',
                          style: AppTextStyles.tiny(
                            color: colors.secondaryTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Dimens.d14.responsive()),
                  Row(
                    children: [
                      if (memberAvatars.isNotEmpty)
                        AppAvatarStack(items: memberAvatars)
                      else if (inviteCode != null && inviteCode!.isNotEmpty)
                        AppPill(
                          label: 'Mã $inviteCode',
                          tone: AppPillTone.green,
                          leadingIcon: KeoIconType.link,
                        )
                      else
                        const SizedBox.shrink(),
                      const Spacer(),
                      if (footerTrailingText != null &&
                          footerTrailingText!.isNotEmpty) ...[
                        Text(
                          footerTrailingText!,
                          style: AppTextStyles.tiny(
                            color: colors.secondaryTextColor,
                          ),
                        ),
                        SizedBox(width: Dimens.d6.responsive()),
                      ],
                      if (onTap != null)
                        KeoIcon(
                          KeoIconType.arrow,
                          size: Dimens.d15.responsive(),
                          color: colors.secondaryTextColor,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomCoverArt extends StatelessWidget {
  const _RoomCoverArt({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final url = imageUrl?.trim() ?? '';
    final isNetwork = url.startsWith('http://') || url.startsWith('https://');

    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.paleGreenColor,
            colors.cameraStageColor,
          ],
        ),
      ),
      child: Center(
        child: KeoIcon(
          KeoIconType.leaf,
          size: Dimens.d40.responsive(),
          color: colors.primaryColor,
        ),
      ),
    );

    if (!isNetwork) {
      return fallback;
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, _) => fallback,
      errorWidget: (context, _, _) => fallback,
    );
  }
}
