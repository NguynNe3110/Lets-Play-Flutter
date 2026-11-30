import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/room_detail_bloc.dart';
import '../bloc/room_detail_event.dart';
import '../bloc/room_detail_state.dart';

class RoomPlanTab extends StatelessWidget {
  const RoomPlanTab({
    required this.state,
    required this.bloc,
    super.key,
  });

  final RoomDetailState state;
  final RoomDetailBloc bloc;

  @override
  Widget build(BuildContext context) {
    final room = state.room!;
    final colors = AppColors.of(context);
    final isOpen = state.isOpen;
    final segments = [
      const AppSegmentItem(value: RoomPlanSubTab.timeline, label: 'Lịch đang đi'),
      AppSegmentItem(
        value: RoomPlanSubTab.ideas,
        label: 'Đề xuất · ${room.proposals.length}',
      ),
      if (isOpen) const AppSegmentItem(value: RoomPlanSubTab.order, label: 'Sắp lịch'),
    ];
    final currentSubTab =
        !isOpen && state.planSubTab == RoomPlanSubTab.order
            ? RoomPlanSubTab.timeline
            : state.planSubTab;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCallout(
          message: isOpen
              ? 'Thêm ý và bình chọn bất cứ lúc nào trong kèo.'
              : 'Kèo chỉ đọc · giữ lại lịch và các ý đã góp.',
          tone: isOpen ? AppCalloutTone.infoGreen : AppCalloutTone.warningPeach,
          icon: isOpen ? KeoIconType.sun : KeoIconType.lock,
        ),
        SizedBox(height: Dimens.d12.responsive()),
        AppSegmentedControl<RoomPlanSubTab>(
          items: segments,
          selectedValue: currentSubTab,
          onChanged: (subTab) => bloc.add(RoomPlanSubTabChanged(subTab: subTab)),
        ),
        SizedBox(height: Dimens.d18.responsive()),
        if (currentSubTab == RoomPlanSubTab.timeline)
          _buildTimelineSection(context, room)
        else if (currentSubTab == RoomPlanSubTab.ideas)
          _buildIdeasSection(context, room)
        else
          _buildOrderSection(context, room),
        SizedBox(height: Dimens.d20.responsive()),
        _buildNotesCard(context, room, colors),
        SizedBox(height: Dimens.d12.responsive()),
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(title: 'Mỗi ý tưởng đều ngang nhau'),
              SizedBox(height: 6),
              Text(
                'Tên người đề xuất và phiếu riêng được giữ kín. Ảnh, bình luận album và sổ tiền có tên để mọi người trao đổi rõ ràng.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineSection(BuildContext context, Room room) {
    final colors = AppColors.of(context);
    final selectedIds = room.selectedProposalIds.isNotEmpty
        ? room.selectedProposalIds
        : (room.selectedProposalId != null ? [room.selectedProposalId!] : const <String>[]);
    final items = selectedIds
        .map((id) => room.proposals.where((p) => p.id == id).firstOrNull)
        .whereType<Proposal>()
        .toList(growable: false);
    final history = state.collaboration?.planHistory ?? const <PlanHistoryEntry>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppSectionHeader(
                title: 'Một ngày của tụi mình',
                subtitle: room.phase == RoomPhase.finalized ? 'Lịch chung đã chốt' : 'Lịch chung',
              ),
            ),
            if (state.isHost && state.isOpen)
              AppButton(
                label: 'Cập nhật lịch',
                variant: AppButtonVariant.outline,
                size: AppButtonSize.small,
                onPressed: () => bloc.add(
                  const RoomPlanSubTabChanged(subTab: RoomPlanSubTab.order),
                ),
              ),
          ],
        ),
        SizedBox(height: Dimens.d14.responsive()),
        if (items.isEmpty)
          AppEmptyState(
            icon: KeoIconType.rooms,
            title: 'Chưa chốt lịch',
            description: 'Cứ thêm ý và bình chọn. Chủ phòng chốt lịch khi cả nhóm sẵn sàng.',
            action: state.isHost && state.isOpen
                ? AppButton(
                    label: 'Lên lịch',
                    variant: AppButtonVariant.primary,
                    onPressed: () => bloc.add(
                      const RoomPlanSubTabChanged(subTab: RoomPlanSubTab.order),
                    ),
                  )
                : null,
          )
        else
          for (var i = 0; i < items.length; i++) ...[
            _TimelineStepTile(
              index: i + 1,
              proposal: items[i],
              editable: state.isOpen,
              onToggleCompleted: () => bloc.add(
                RoomProposalCompletionToggled(
                  proposalId: items[i].id,
                  completed: !items[i].completed,
                ),
              ),
            ),
            if (i < items.length - 1) SizedBox(height: Dimens.d10.responsive()),
          ],
        if (history.isNotEmpty) ...[
          SizedBox(height: Dimens.d12.responsive()),
          AppButton(
            label: 'Xem ${history.length} thay đổi lịch trước',
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: () => _showPlanHistorySheet(context, history),
          ),
        ],
        SizedBox(height: Dimens.d14.responsive()),
        Wrap(
          spacing: Dimens.d10.responsive(),
          runSpacing: Dimens.d10.responsive(),
          children: [
            AppButton(
              label: 'Mở album',
              leadingIcon: KeoIconType.gallery,
              variant: AppButtonVariant.soft,
              onPressed: () => bloc.add(const RoomDetailTabChanged(tab: RoomDetailTab.album)),
            ),
            if (state.isHost && state.isOpen)
              AppButton(
                label: 'Kết thúc kèo',
                variant: AppButtonVariant.outline,
                onPressed: () => _confirmLifecycle(
                  context,
                  title: 'Kết thúc kèo',
                  message: 'Kèo sẽ chuyển sang trạng thái Đã kết thúc. Không tự quyết toán công nợ.',
                  onConfirm: () => bloc.add(const RoomEnded()),
                ),
              ),
            if (state.isHost && !state.isOpen && room.status == RoomStatus.ended)
              AppButton(
                label: 'Mở lại kèo',
                variant: AppButtonVariant.soft,
                onPressed: () => _confirmLifecycle(
                  context,
                  title: 'Mở lại kèo',
                  message: 'Mở lại kèo để mọi người tiếp tục thêm ý và bình chọn.',
                  onConfirm: () => bloc.add(const RoomReopened()),
                ),
              ),
          ],
        ),
        if (room.planNotes != null && room.planNotes!.isNotEmpty) ...[
          SizedBox(height: Dimens.d12.responsive()),
          Text(
            'Ghi chú lịch: ${room.planNotes}',
            style: AppTextStyles.tiny(color: colors.secondaryTextColor),
          ),
        ],
      ],
    );
  }

  Widget _buildIdeasSection(BuildContext context, Room room) {
    final answered = room.proposals.where((p) => p.myVoteValue != null).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppSectionHeader(
                title: 'Nảy ra ý gì mới?',
                subtitle: '$answered/${room.proposals.length} ý bạn đã chọn · lưu từng lần chạm',
              ),
            ),
            if (state.isOpen)
              AppButton(
                label: 'Thêm ý',
                leadingIcon: KeoIconType.plus,
                variant: AppButtonVariant.primary,
                size: AppButtonSize.small,
                onPressed: () => _openProposalSheet(context),
              ),
          ],
        ),
        SizedBox(height: Dimens.d14.responsive()),
        if (room.proposals.isEmpty)
          const AppEmptyState(
            icon: KeoIconType.leaf,
            title: 'Thêm một ý cho cuộc hẹn',
            description: 'Bạn có thể góp ý và bình chọn suốt thời gian kèo còn hoạt động.',
          )
        else
          for (var i = 0; i < room.proposals.length; i++) ...[
            if (i > 0) SizedBox(height: Dimens.d12.responsive()),
            _ProposalCard(
              proposal: room.proposals[i],
              isOpen: state.isOpen,
              inPlan: room.selectedProposalIds.contains(room.proposals[i].id),
              onVote: (value) => bloc.add(
                RoomProposalVoted(proposalId: room.proposals[i].id, value: value),
              ),
              onEdit: () => _openProposalSheet(context, existing: room.proposals[i]),
              onDelete: () => bloc.add(
                RoomProposalDeleted(proposalId: room.proposals[i].id),
              ),
              onComment: () => _openProposalCommentSheet(context, room.proposals[i]),
            ),
          ],
      ],
    );
  }

  Widget _buildOrderSection(BuildContext context, Room room) {
    final colors = AppColors.of(context);
    final ordered = [...room.proposals]
      ..sort((a, b) => b.bordaScore.compareTo(a.bordaScore));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          title: 'Lên lịch cho cả nhóm',
          subtitle: 'Chọn hoạt động và sắp thứ tự ưu tiên theo điểm Borda.',
        ),
        SizedBox(height: Dimens.d14.responsive()),
        if (ordered.isEmpty)
          const AppEmptyState(
            icon: KeoIconType.rooms,
            title: 'Chưa có đề xuất nào',
            description: 'Thêm ít nhất một đề xuất trước khi chốt lịch.',
          )
        else ...[
          for (final proposal in ordered) ...[
            AppChoiceTile(
              title: proposal.title,
              subtitle: '${proposal.bordaScore} điểm Borda · ${proposal.voteCount} lượt chọn',
              selected: state.draftOrderIds.contains(proposal.id),
              onChanged: (_) => bloc.add(RoomDraftOrderToggled(proposalId: proposal.id)),
            ),
            SizedBox(height: Dimens.d8.responsive()),
          ],
          if (state.isHost && state.draftOrderIds.isNotEmpty) ...[
            SizedBox(height: Dimens.d14.responsive()),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Thứ tự lịch cuối (${state.draftOrderIds.length} chặng)',
                    style: AppTextStyles.h3(color: colors.primaryTextColor),
                  ),
                  SizedBox(height: Dimens.d10.responsive()),
                  for (var i = 0; i < state.draftOrderIds.length; i++)
                    _OrderRow(
                      index: i,
                      total: state.draftOrderIds.length,
                      title: room.proposals
                              .where((p) => p.id == state.draftOrderIds[i])
                              .firstOrNull
                              ?.title ??
                          'Hoạt động',
                      onMoveUp: () => bloc.add(RoomDraftOrderMoved(index: i, delta: -1)),
                      onMoveDown: () => bloc.add(RoomDraftOrderMoved(index: i, delta: 1)),
                    ),
                  SizedBox(height: Dimens.d14.responsive()),
                  AppButton(
                    label: 'Chốt lịch cho cả nhóm',
                    variant: AppButtonVariant.primary,
                    isExpanded: true,
                    isLoading: state.isSubmitting,
                    onPressed: state.isSubmitting
                        ? null
                        : () => _openSealPlanSheet(context, room),
                  ),
                ],
              ),
            ),
          ] else if (!state.isHost)
            const AppCallout(
              message: 'Chủ phòng sẽ chốt thứ tự lịch cuối từ các đề xuất đã được bình chọn.',
              tone: AppCalloutTone.infoGreen,
            ),
        ],
      ],
    );
  }

  Widget _buildNotesCard(BuildContext context, Room room, AppColors colors) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lưu ý cho nhau',
                  style: AppTextStyles.h3(color: colors.primaryTextColor),
                ),
              ),
              if (state.isHost && state.isOpen)
                AppIconButton(
                  icon: KeoIconType.edit,
                  tooltip: 'Sửa lưu ý chung',
                  size: Dimens.d40.responsive(),
                  onPressed: () => _openNotesSheet(context, room.planNotes ?? ''),
                ),
            ],
          ),
          SizedBox(height: Dimens.d8.responsive()),
          Text(
            room.planNotes != null && room.planNotes!.isNotEmpty
                ? room.planNotes!
                : 'Ngân sách, giờ về hay món không ăn được — nhắc nhau ở đây.',
            style: AppTextStyles.sub(color: colors.secondaryTextColor),
          ),
        ],
      ),
    );
  }

  void _openProposalSheet(BuildContext context, {Proposal? existing}) {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final descController = TextEditingController(text: existing?.description ?? '');
    final locationController = TextEditingController(text: existing?.location ?? '');
    final costController = TextEditingController(
      text: existing?.estimatedCostPerPerson?.toString() ?? '',
    );

    showKeoBottomSheet<void>(
      context: context,
      title: existing == null ? 'Mình muốn…' : 'Sửa đề xuất',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            title: 'Mình muốn làm gì?',
            hintText: 'Một quán mới, một buổi dạo quanh…',
            controller: titleController,
          ),
          SizedBox(height: Dimens.d12.responsive()),
          AppTextField(
            title: 'Ghi chú',
            hintText: 'Thời gian phù hợp, món ngon…',
            controller: descController,
            maxLines: 3,
          ),
          SizedBox(height: Dimens.d12.responsive()),
          AppTextField(
            title: 'Địa điểm (tùy chọn)',
            hintText: 'Ví dụ: Hồ Tuyền Lâm',
            controller: locationController,
          ),
          SizedBox(height: Dimens.d12.responsive()),
          AppTextField(
            title: 'Chi phí dự kiến mỗi người (VND)',
            hintText: 'Để trống nếu chưa rõ',
            controller: costController,
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: Dimens.d12.responsive()),
          const AppCallout(
            message: 'Mọi người, kể cả chủ phòng, không thấy tên người đề xuất.',
            tone: AppCalloutTone.infoGreen,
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
                  label: 'Lưu ý tưởng',
                  variant: AppButtonVariant.primary,
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) {
                      KeoToast.show(context, 'Vui lòng nhập tên ý tưởng.');

                      return;
                    }
                    final cost = int.tryParse(costController.text.trim());
                    bloc.add(
                      RoomProposalSaved(
                        proposalId: existing?.id,
                        title: title,
                        description: descController.text.trim().isEmpty
                            ? null
                            : descController.text.trim(),
                        location: locationController.text.trim().isEmpty
                            ? null
                            : locationController.text.trim(),
                        estimatedCostPerPerson: cost,
                      ),
                    );
                    Navigator.of(context, rootNavigator: true).maybePop();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openProposalCommentSheet(BuildContext context, Proposal proposal) {
    final controller = TextEditingController();
    showKeoBottomSheet<void>(
      context: context,
      title: 'Thảo luận ẩn danh',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final comment in proposal.comments) ...[
            CommentItem(
              authorName: comment.writtenByMe ? 'Bạn' : 'Thành viên ẩn danh',
              text: comment.content,
            ),
          ],
          if (proposal.comments.isEmpty)
            const AppCallout(
              message: 'Chưa có bình luận nào cho đề xuất này.',
              tone: AppCalloutTone.infoGreen,
            ),
          if (state.isOpen) ...[
            SizedBox(height: Dimens.d12.responsive()),
            AppTextField(
              title: 'Ý kiến của bạn',
              hintText: 'Viết góp ý ẩn danh…',
              controller: controller,
              maxLines: 2,
            ),
            SizedBox(height: Dimens.d12.responsive()),
            AppButton(
              label: 'Gửi ý kiến',
              leadingIcon: KeoIconType.send,
              variant: AppButtonVariant.primary,
              isExpanded: true,
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) {
                  return;
                }
                bloc.add(
                  RoomProposalCommentAdded(proposalId: proposal.id, content: text),
                );
                Navigator.of(context, rootNavigator: true).maybePop();
              },
            ),
          ],
        ],
      ),
    );
  }

  void _openSealPlanSheet(BuildContext context, Room room) {
    final timeController = TextEditingController(text: room.eventTime ?? '');
    final notesController = TextEditingController(text: room.planNotes ?? '');
    showKeoBottomSheet<void>(
      context: context,
      title: 'Chốt kế hoạch chung',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            title: 'Giờ bắt đầu (HH:mm, tùy chọn)',
            hintText: 'Ví dụ: 08:30',
            controller: timeController,
          ),
          SizedBox(height: Dimens.d12.responsive()),
          AppTextField(
            title: 'Lưu ý cho cả nhóm (tùy chọn)',
            hintText: 'Ví dụ: Hẹn ở cổng trước 10 phút',
            controller: notesController,
            maxLines: 2,
          ),
          SizedBox(height: Dimens.d16.responsive()),
          AppButton(
            label: 'Xác nhận chốt lịch',
            variant: AppButtonVariant.primary,
            isExpanded: true,
            onPressed: () {
              bloc.add(
                RoomItineraryPublished(
                  eventTime: timeController.text.trim(),
                  notes: notesController.text.trim(),
                ),
              );
              Navigator.of(context, rootNavigator: true).maybePop();
            },
          ),
        ],
      ),
    );
  }

  void _openNotesSheet(BuildContext context, String initialNotes) {
    final controller = TextEditingController(text: initialNotes);
    showKeoBottomSheet<void>(
      context: context,
      title: 'Nhắc nhau một chút',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            title: 'Lưu ý chung',
            hintText: 'Ngân sách, món không ăn, giờ cần về…',
            controller: controller,
            maxLines: 3,
          ),
          SizedBox(height: Dimens.d16.responsive()),
          AppButton(
            label: 'Lưu ghi chú',
            variant: AppButtonVariant.primary,
            isExpanded: true,
            onPressed: () {
              bloc.add(RoomNotesUpdated(notes: controller.text.trim()));
              Navigator.of(context, rootNavigator: true).maybePop();
            },
          ),
        ],
      ),
    );
  }

  void _showPlanHistorySheet(BuildContext context, List<PlanHistoryEntry> history) {
    showKeoBottomSheet<void>(
      context: context,
      title: 'Lịch sử thay đổi lịch',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in history.reversed)
            AppListRow(
              title: entry.summary,
              subtitle: entry.actor,
            ),
        ],
      ),
    );
  }

  void _confirmLifecycle(
    BuildContext context, {
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showKeoBottomSheet<void>(
      context: context,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCallout(message: message, tone: AppCalloutTone.warningPeach),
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
                  label: title,
                  variant: AppButtonVariant.primary,
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).maybePop();
                    onConfirm();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineStepTile extends StatelessWidget {
  const _TimelineStepTile({
    required this.index,
    required this.proposal,
    required this.editable,
    required this.onToggleCompleted,
  });

  final int index;
  final Proposal proposal;
  final bool editable;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return AppCard(
      backgroundColor: proposal.completed ? colors.paleGreenColor : colors.paperColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: Dimens.d34.responsive(),
            height: Dimens.d34.responsive(),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: proposal.completed ? colors.primaryColor : colors.paleGreenColor,
              shape: BoxShape.circle,
            ),
            child: proposal.completed
                ? KeoIcon(
                    KeoIconType.check,
                    size: Dimens.d16.responsive(),
                    color: colors.onPrimaryColor,
                  )
                : Text(
                    '$index',
                    style: AppTextStyles.buttonSmall(color: colors.primaryColor),
                  ),
          ),
          SizedBox(width: Dimens.d12.responsive()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  proposal.title,
                  style: AppTextStyles.h3(color: colors.primaryTextColor),
                ),
                if (proposal.description != null && proposal.description!.isNotEmpty) ...[
                  SizedBox(height: Dimens.d4.responsive()),
                  Text(
                    proposal.description!,
                    style: AppTextStyles.sub(color: colors.secondaryTextColor),
                  ),
                ],
                if (proposal.location != null && proposal.location!.isNotEmpty) ...[
                  SizedBox(height: Dimens.d6.responsive()),
                  Text(
                    proposal.location!,
                    style: AppTextStyles.tiny(color: colors.secondaryTextColor),
                  ),
                ],
                if (editable) ...[
                  SizedBox(height: Dimens.d10.responsive()),
                  AppButton(
                    label: proposal.completed ? 'Đã xong · hoàn tác' : 'Đánh dấu đã xong',
                    variant: proposal.completed
                        ? AppButtonVariant.soft
                        : AppButtonVariant.outline,
                    size: AppButtonSize.small,
                    onPressed: onToggleCompleted,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({
    required this.proposal,
    required this.isOpen,
    required this.inPlan,
    required this.onVote,
    required this.onEdit,
    required this.onDelete,
    required this.onComment,
  });

  final Proposal proposal;
  final bool isOpen;
  final bool inPlan;
  final ValueChanged<int> onVote;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onComment;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    const voteOptions = [
      (2, 'Rất muốn'),
      (1, 'Đi cùng được'),
      (0, 'Để dịp khác'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppPill(
                label: inPlan ? 'Trong lịch đang đi' : 'Ý tưởng cho nhóm',
                tone: inPlan ? AppPillTone.green : AppPillTone.neutral,
              ),
              const Spacer(),
              if (proposal.createdByMe)
                const AppPill(
                  label: 'Ý của bạn',
                  tone: AppPillTone.green,
                ),
            ],
          ),
          SizedBox(height: Dimens.d10.responsive()),
          Text(
            proposal.title,
            style: AppTextStyles.h3(color: colors.primaryTextColor),
          ),
          if (proposal.description != null && proposal.description!.isNotEmpty) ...[
            SizedBox(height: Dimens.d4.responsive()),
            Text(
              proposal.description!,
              style: AppTextStyles.sub(color: colors.secondaryTextColor),
            ),
          ],
          SizedBox(height: Dimens.d10.responsive()),
          Wrap(
            spacing: Dimens.d12.responsive(),
            runSpacing: Dimens.d6.responsive(),
            children: [
              Text(
                proposal.estimatedCostPerPerson == null
                    ? 'Chưa có chi phí'
                    : '${proposal.estimatedCostPerPerson}đ/người',
                style: AppTextStyles.tiny(color: colors.secondaryTextColor),
              ),
              Text(
                '${proposal.bordaScore} điểm · ${proposal.voteCount} lượt chọn',
                style: AppTextStyles.tiny(color: colors.secondaryTextColor),
              ),
            ],
          ),
          if (isOpen) ...[
            SizedBox(height: Dimens.d12.responsive()),
            Row(
              children: [
                for (var i = 0; i < voteOptions.length; i++) ...[
                  if (i > 0) SizedBox(width: Dimens.d6.responsive()),
                  Expanded(
                    child: AppButton(
                      label: voteOptions[i].$2,
                      variant: proposal.myVoteValue == voteOptions[i].$1
                          ? AppButtonVariant.soft
                          : AppButtonVariant.outline,
                      size: AppButtonSize.small,
                      onPressed: () => onVote(voteOptions[i].$1),
                    ),
                  ),
                ],
              ],
            ),
          ],
          SizedBox(height: Dimens.d10.responsive()),
          Row(
            children: [
              AppButton(
                label: 'Góp ý (${proposal.comments.length})',
                leadingIcon: KeoIconType.chat,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: onComment,
              ),
              const Spacer(),
              if (isOpen && proposal.createdByMe && !inPlan) ...[
                AppButton(
                  label: 'Sửa',
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.small,
                  onPressed: onEdit,
                ),
                SizedBox(width: Dimens.d6.responsive()),
                AppIconButton(
                  icon: KeoIconType.trash,
                  tooltip: 'Xóa đề xuất',
                  variant: AppIconButtonVariant.pale,
                  size: Dimens.d40.responsive(),
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    required this.index,
    required this.total,
    required this.title,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final int index;
  final int total;
  final String title;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: Dimens.d8.responsive()),
      child: AppCard(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.d12.responsive(),
          vertical: Dimens.d8.responsive(),
        ),
        child: Row(
          children: [
            Text(
              '${index + 1}',
              style: AppTextStyles.tinyStrong(color: colors.primaryColor),
            ),
            SizedBox(width: Dimens.d10.responsive()),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.subStrong(color: colors.primaryTextColor),
              ),
            ),
            AppIconButton(
              icon: KeoIconType.up,
              tooltip: 'Đưa lên',
              size: Dimens.d40.responsive(),
              onPressed: index == 0 ? null : onMoveUp,
            ),
            AppIconButton(
              icon: KeoIconType.down,
              tooltip: 'Đưa xuống',
              size: Dimens.d40.responsive(),
              onPressed: index == total - 1 ? null : onMoveDown,
            ),
          ],
        ),
      ),
    );
  }
}
