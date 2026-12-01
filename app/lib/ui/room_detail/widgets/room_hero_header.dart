import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app.dart';

class RoomHeroHeader extends StatelessWidget {
  const RoomHeroHeader({required this.room, super.key});

  final Room room;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final phaseLabel = RoomCard.mapRoomStatusLabel(status: room.status, phase: room.phase);
    final timeParts = <String>[
      if (room.eventDate != null && room.eventDate!.isNotEmpty) room.eventDate!,
      if (room.eventTime != null && room.eventTime!.isNotEmpty) room.eventTime!,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                room.name.isEmpty ? 'Kèo chưa đặt tên' : room.name,
                style: AppTextStyles.h1(color: colors.primaryTextColor),
              ),
            ),
            SizedBox(width: Dimens.d10.responsive()),
            AppPill(
              label: phaseLabel,
              tone: room.status == RoomStatus.open ? AppPillTone.green : AppPillTone.orange,
            ),
          ],
        ),
        SizedBox(height: Dimens.d8.responsive()),
        Wrap(
          spacing: Dimens.d14.responsive(),
          runSpacing: Dimens.d6.responsive(),
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KeoIcon(
                  KeoIconType.pin,
                  size: Dimens.d14.responsive(),
                  color: colors.secondaryTextColor,
                ),
                SizedBox(width: Dimens.d5.responsive()),
                Flexible(
                  child: Text(
                    room.region?.isNotEmpty == true ? room.region! : 'Chưa chọn nơi hẹn',
                    style: AppTextStyles.tiny(color: colors.secondaryTextColor),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KeoIcon(
                  KeoIconType.clock,
                  size: Dimens.d14.responsive(),
                  color: colors.secondaryTextColor,
                ),
                SizedBox(width: Dimens.d5.responsive()),
                Flexible(
                  child: Text(
                    timeParts.isEmpty ? 'Chưa chốt giờ' : timeParts.join(' · '),
                    style: AppTextStyles.tiny(color: colors.secondaryTextColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

void showInviteCodeSheet(BuildContext context, String inviteCode) {
  final colors = AppColors.of(context);
  showKeoBottomSheet<void>(
    context: context,
    title: 'Mời bạn vào kèo',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppCard(
          backgroundColor: colors.paleGreenColor,
          padding: EdgeInsets.symmetric(
            horizontal: Dimens.d20.responsive(),
            vertical: Dimens.d20.responsive(),
          ),
          child: SelectableText(
            inviteCode.isEmpty ? '---' : inviteCode,
            textAlign: TextAlign.center,
            style: AppTextStyles.h1(color: colors.primaryColor),
          ),
        ),
        SizedBox(height: Dimens.d14.responsive()),
        const AppCallout(
          message:
              'Người tham gia sau xem được lịch sử ảnh album còn tồn tại. Việc vào phòng không tự kết bạn hoặc cấp quyền ảnh cá nhân.',
          tone: AppCalloutTone.infoGreen,
        ),
        SizedBox(height: Dimens.d16.responsive()),
        AppButton(
          label: 'Sao chép mã mời',
          leadingIcon: KeoIconType.link,
          variant: AppButtonVariant.primary,
          isExpanded: true,
          onPressed: inviteCode.isEmpty
              ? null
              : () async {
                  await Clipboard.setData(ClipboardData(text: inviteCode));
                  if (context.mounted) {
                    await Navigator.of(context, rootNavigator: true).maybePop();
                    if (context.mounted) {
                      KeoToast.show(context, 'Đã sao chép mã mời $inviteCode');
                    }
                  }
                },
        ),
      ],
    ),
  );
}
