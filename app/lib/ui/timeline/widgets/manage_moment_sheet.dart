import 'package:cached_network_image/cached_network_image.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app.dart';
import '../bloc/timeline_bloc.dart';
import '../bloc/timeline_event.dart';
import '../bloc/timeline_state.dart';

void showManageMomentSheet({
  required BuildContext context,
  required TimelineBloc bloc,
  required String momentId,
}) {
  showKeoBottomSheet<void>(
    context: context,
    title: 'Ảnh của bạn đang được chia sẻ ở đâu?',
    child: BlocProvider.value(
      value: bloc,
      child: BlocBuilder<TimelineBloc, TimelineState>(
        buildWhen: (previous, current) =>
            previous.moments != current.moments ||
            previous.availableRooms != current.availableRooms ||
            previous.isSubmitting != current.isSubmitting,
        builder: (sheetContext, state) {
          final moment = state.moments
              .where((m) => m.momentId == momentId)
              .firstOrNull;
          if (moment == null) {
            return const AppEmptyState(
              icon: KeoIconType.gallery,
              title: 'Ảnh đã được xóa',
              description: 'Khoảnh khắc này không còn trong thư viện.',
            );
          }

          final colors = AppColors.of(sheetContext);
          final imageUrl =
              (moment.thumbnailUrl != null && moment.thumbnailUrl!.isNotEmpty)
                  ? moment.thumbnailUrl!
                  : moment.url;
          final activePlacements = moment.placements
              .where((p) => p.status.isEmpty || p.status == 'ACTIVE')
              .toList(growable: false);
          final roomNames = {
            for (final room in state.availableRooms) room.id: room.name,
          };

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
                  child: SizedBox(
                    width: Dimens.d200.responsive(),
                    height: Dimens.d200.responsive(),
                    child: imageUrl.startsWith('http://') ||
                            imageUrl.startsWith('https://')
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                          )
                        : ColoredBox(
                            color: colors.cameraStageColor,
                            child: Center(
                              child: KeoIcon(
                                KeoIconType.gallery,
                                size: Dimens.d32.responsive(),
                                color: colors.secondaryTextColor,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: Dimens.d12.responsive()),
              Text(
                moment.caption != null && moment.caption!.isNotEmpty
                    ? moment.caption!
                    : 'Không có chú thích',
                style: AppTextStyles.body(color: colors.primaryTextColor),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: Dimens.d16.responsive()),
              if (activePlacements.isEmpty)
                const AppCallout(
                  message: 'Ảnh đang chỉ còn trong thư viện của bạn.',
                  tone: AppCalloutTone.infoGreen,
                )
              else
                AppCard(
                  padding: EdgeInsets.symmetric(horizontal: Dimens.d14.responsive()),
                  child: Column(
                    children: [
                      for (var i = 0; i < activePlacements.length; i++)
                        AppListRow(
                          leading: KeoIcon(
                            activePlacements[i].kind == PlacementKind.room
                                ? KeoIconType.users
                                : KeoIconType.eye,
                            size: Dimens.d19.responsive(),
                            color: colors.primaryColor,
                          ),
                          title: activePlacements[i].kind == PlacementKind.room
                              ? 'Album ${roomNames[activePlacements[i].roomId] ?? activePlacements[i].roomId ?? 'kèo'}'
                              : 'Dòng cá nhân',
                          subtitle: activePlacements[i].kind == PlacementKind.room
                              ? 'Nội dung nhóm có quyền riêng'
                              : 'Không cấp quyền vào album nhóm',
                          showDivider: i < activePlacements.length - 1,
                          trailing: AppButton(
                            label: 'Gỡ',
                            variant: AppButtonVariant.outline,
                            size: AppButtonSize.small,
                            onPressed: state.isSubmitting
                                ? null
                                : () => bloc.add(
                                      TimelinePlacementRemoved(
                                        placementId: activePlacements[i].id,
                                      ),
                                    ),
                          ),
                        ),
                    ],
                  ),
                ),
              SizedBox(height: Dimens.d16.responsive()),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Chia sẻ thêm nơi khác',
                      variant: AppButtonVariant.soft,
                      onPressed: state.isSubmitting
                          ? null
                          : () => _openAttachRoomSheet(
                                sheetContext,
                                bloc,
                                moment,
                                state.availableRooms,
                              ),
                    ),
                  ),
                  SizedBox(width: Dimens.d8.responsive()),
                  Expanded(
                    child: AppButton(
                      label: 'Xóa ở mọi nơi',
                      variant: AppButtonVariant.danger,
                      onPressed: state.isSubmitting
                          ? null
                          : () => _confirmDeleteMoment(
                                sheetContext,
                                bloc,
                                moment.momentId,
                              ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Dimens.d10.responsive()),
              Text(
                'Gỡ một nơi không xóa ảnh gốc. Xóa mọi nơi thu hồi cả ảnh tham chiếu trong tin nhắn.',
                style: AppTextStyles.tiny(color: colors.secondaryTextColor),
              ),
            ],
          );
        },
      ),
    ),
  );
}

void _openAttachRoomSheet(
  BuildContext context,
  TimelineBloc bloc,
  Moment moment,
  List<AccountRoom> rooms,
) {
  final attachedRoomIds = moment.placements
      .where((p) => p.kind == PlacementKind.room && (p.status.isEmpty || p.status == 'ACTIVE'))
      .map((p) => p.roomId)
      .whereType<String>()
      .toSet();
  final eligible = rooms
      .where((r) => !attachedRoomIds.contains(r.id) && r.status != RoomStatus.cancelled)
      .toList(growable: false);

  showKeoBottomSheet<void>(
    context: context,
    title: 'Chia sẻ thêm vào album kèo',
    child: eligible.isEmpty
        ? const AppEmptyState(
            icon: KeoIconType.rooms,
            title: 'Chưa có kèo phù hợp',
            description: 'Ảnh này đã có mặt ở các kèo hiện tại của bạn.',
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final room in eligible)
                AppListRow(
                  leading: const KeoIcon(KeoIconType.rooms),
                  title: room.name.isEmpty ? 'Kèo chưa đặt tên' : room.name,
                  subtitle: room.region,
                  showChevron: true,
                  onTap: () {
                    bloc.add(
                      TimelineMomentAttachedToRoom(
                        momentId: moment.momentId,
                        roomId: room.id,
                      ),
                    );
                    Navigator.of(context, rootNavigator: true).maybePop();
                  },
                ),
            ],
          ),
  );
}

void _confirmDeleteMoment(
  BuildContext context,
  TimelineBloc bloc,
  String momentId,
) {
  showKeoBottomSheet<void>(
    context: context,
    title: 'Xóa ảnh ở mọi nơi',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppCallout(
          message:
              'Ảnh biến mất khỏi dòng cá nhân, album và tham chiếu trong tin nhắn. Đoạn chữ tin nhắn vẫn còn.',
          tone: AppCalloutTone.warningPeach,
        ),
        SizedBox(height: Dimens.d16.responsive()),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Để sau',
                variant: AppButtonVariant.outline,
                onPressed: () => Navigator.of(context, rootNavigator: true).maybePop(),
              ),
            ),
            SizedBox(width: Dimens.d8.responsive()),
            Expanded(
              child: AppButton(
                label: 'Xóa ảnh ở mọi nơi',
                variant: AppButtonVariant.danger,
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).maybePop();
                  Navigator.of(context, rootNavigator: true).maybePop();
                  bloc.add(TimelineMomentDeleted(momentId: momentId));
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
