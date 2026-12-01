import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/room_detail_bloc.dart';
import '../bloc/room_detail_event.dart';
import '../bloc/room_detail_state.dart';

class RoomMoneyTab extends StatelessWidget {
  const RoomMoneyTab({required this.state, required this.bloc, super.key});

  final RoomDetailState state;
  final RoomDetailBloc bloc;

  @override
  Widget build(BuildContext context) {
    final room = state.room!;
    final data = state.expenses ?? const RoomExpenses();
    final colors = AppColors.of(context);
    final myId = state.myMembershipId;

    final totalSpent = data.expenses.fold<int>(0, (sum, e) => sum + e.totalAmount);
    final myPaid = data.expenses.fold<int>(
      0,
      (sum, e) =>
          sum + e.payers.where((p) => p.membershipId == myId).fold<int>(0, (s, p) => s + p.amount),
    );
    final myBalance =
        data.balances.members.where((m) => m.membershipId == myId).firstOrNull?.netAmount ?? 0;
    final hasPaidSettlement = data.balances.settlements.any(
      (s) => s.status == SettlementStatus.paid,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          backgroundColor: colors.paleGreenColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          myBalance >= 0 ? 'Bạn còn được nhận' : 'Bạn còn cần trả',
                          style: AppTextStyles.tiny(color: colors.primaryColor),
                        ),
                        SizedBox(height: Dimens.d6.responsive()),
                        Text(
                          _cash(myBalance.abs()),
                          style: AppTextStyles.h1(color: colors.primaryColor),
                        ),
                      ],
                    ),
                  ),
                  AppButton(
                    label: 'Thêm chi',
                    leadingIcon: KeoIconType.plus,
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.small,
                    onPressed: () => _openExpenseFormSheet(context, room, hasPaidSettlement),
                  ),
                ],
              ),
              SizedBox(height: Dimens.d12.responsive()),
              Wrap(
                spacing: Dimens.d18.responsive(),
                runSpacing: Dimens.d6.responsive(),
                children: [
                  Text(
                    'Tổng chi nhóm  ${_cash(totalSpent)}',
                    style: AppTextStyles.tiny(color: colors.primaryColor),
                  ),
                  Text(
                    'Bạn đã ứng  ${_cash(myPaid)}',
                    style: AppTextStyles.tiny(color: colors.primaryColor),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: Dimens.d20.responsive()),
        const AppSectionHeader(title: 'Các khoản chi'),
        SizedBox(height: Dimens.d10.responsive()),
        if (data.expenses.isEmpty)
          const AppEmptyState(
            icon: KeoIconType.wallet,
            title: 'Chưa ghi khoản chi nào',
            description: 'Thêm khoản chi đầu tiên để hệ thống tự chia và tính số dư.',
          )
        else
          AppCard(
            padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
            child: Column(
              children: [
                for (var i = 0; i < data.expenses.length; i++)
                  AppListRow(
                    leading: CircleAvatar(
                      backgroundColor: colors.paleGreenColor,
                      child: KeoIcon(
                        KeoIconType.wallet,
                        size: Dimens.d18.responsive(),
                        color: colors.primaryColor,
                      ),
                    ),
                    title: data.expenses[i].title,
                    subtitle:
                        '${data.expenses[i].payers.map((p) => p.displayName).join(', ')} đã ứng · ${data.expenses[i].shares.length} người',
                    amountText: _cash(data.expenses[i].totalAmount),
                    showChevron: true,
                    showDivider: i < data.expenses.length - 1,
                    onTap: () =>
                        _openExpenseDetailSheet(context, room, data.expenses[i], hasPaidSettlement),
                  ),
              ],
            ),
          ),
        SizedBox(height: Dimens.d20.responsive()),
        const AppSectionHeader(title: 'Cần thanh toán'),
        SizedBox(height: Dimens.d10.responsive()),
        if (data.balances.suggestedTransfers.isEmpty)
          const AppCard(child: Text('Cả nhóm đã cân bằng.'))
        else
          AppCard(
            padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
            child: Column(
              children: [
                for (var i = 0; i < data.balances.suggestedTransfers.length; i++) ...[
                  _SuggestedTransferRow(
                    transfer: data.balances.suggestedTransfers[i],
                    isMyDebt: data.balances.suggestedTransfers[i].fromMembershipId == myId,
                    showDivider: i < data.balances.suggestedTransfers.length - 1,
                    onRecordPaid: () => bloc.add(
                      RoomSettlementCreated(
                        fromMembershipId: data.balances.suggestedTransfers[i].fromMembershipId,
                        toMembershipId: data.balances.suggestedTransfers[i].toMembershipId,
                        amount: data.balances.suggestedTransfers[i].amount,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        SizedBox(height: Dimens.d20.responsive()),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text('Số dư từng người', style: AppTextStyles.subStrong()),
          children: [
            if (data.balances.members.isNotEmpty)
              AppCard(
                padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
                child: Column(
                  children: [
                    for (var i = 0; i < data.balances.members.length; i++)
                      AppListRow(
                        leading: AppAvatar(
                          name: data.balances.members[i].displayName,
                          size: AppAvatarSize.small,
                        ),
                        title: data.balances.members[i].displayName,
                        amountText:
                            '${data.balances.members[i].netAmount > 0 ? '+' : ''}${_cash(data.balances.members[i].netAmount)}',
                        isAmountPositive: data.balances.members[i].netAmount >= 0,
                        showDivider: i < data.balances.members.length - 1,
                      ),
                  ],
                ),
              ),
          ],
        ),
        if (data.balances.settlements.isNotEmpty) ...[
          SizedBox(height: Dimens.d20.responsive()),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
title: Text('Lịch sử thanh toán', style: AppTextStyles.subStrong()),
            children: [
              AppCard(
                padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
                child: Column(
                  children: [
                    for (var i = 0; i < data.balances.settlements.length; i++)
                      AppListRow(
                        title:
                            '${data.balances.settlements[i].from} → ${data.balances.settlements[i].to}',
                        subtitle: data.balances.settlements[i].status == SettlementStatus.paid
                            ? 'Đã xác nhận nhận tiền'
                            : 'Đang chờ xác nhận',
                        amountText: _cash(data.balances.settlements[i].amount),
                        showDivider: i < data.balances.settlements.length - 1,
                        trailing:
                            (state.isHost || data.balances.settlements[i].toMembershipId == myId)
                            ? AppButton(
                                label: data.balances.settlements[i].status == SettlementStatus.paid
                                    ? 'Đánh dấu chờ'
                                    : 'Đã nhận',
                                variant: AppButtonVariant.soft,
                                size: AppButtonSize.small,
                                onPressed: () => bloc.add(
                                  RoomSettlementStatusUpdated(
                                    settlementId: data.balances.settlements[i].id,
                                    status:
                                        data.balances.settlements[i].status == SettlementStatus.paid
                                        ? SettlementStatus.pending
                                        : SettlementStatus.paid,
                                  ),
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _openExpenseDetailSheet(
    BuildContext context,
    Room room,
    Expense expense,
    bool hasPaidSettlement,
  ) {
    showKeoBottomSheet<void>(
      context: context,
      title: expense.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppStatCard(
            label: 'Tổng khoản chi',
            value: _cash(expense.totalAmount),
            caption: 'Đã tính vào số dư nhóm',
            isAccent: true,
          ),
          SizedBox(height: Dimens.d16.responsive()),
          const AppSectionHeader(title: 'Người đã ứng'),
          for (final payer in expense.payers)
            AppListRow(
              leading: AppAvatar(name: payer.displayName, size: AppAvatarSize.small),
              title: payer.displayName,
              amountText: _cash(payer.amount),
            ),
          SizedBox(height: Dimens.d14.responsive()),
          const AppSectionHeader(title: 'Phần mỗi người'),
          for (final share in expense.shares)
            AppListRow(
              leading: AppAvatar(name: share.displayName, size: AppAvatarSize.small),
              title: share.displayName,
              amountText: _cash(share.amount),
            ),
          if (expense.note != null && expense.note!.isNotEmpty) ...[
            SizedBox(height: Dimens.d12.responsive()),
            AppCallout(message: expense.note!, tone: AppCalloutTone.infoGreen),
          ],
          SizedBox(height: Dimens.d16.responsive()),
          if (hasPaidSettlement)
            const AppCallout(
              message: 'Phòng đã có thanh toán được xác nhận nên không thể sửa hoặc xóa khoản chi.',
              tone: AppCalloutTone.warningPeach,
            )
          else
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Sửa',
                    variant: AppButtonVariant.soft,
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).maybePop();
                      _openExpenseFormSheet(context, room, hasPaidSettlement, existing: expense);
                    },
                  ),
                ),
                SizedBox(width: Dimens.d8.responsive()),
                Expanded(
                  child: AppButton(
                    label: 'Xóa',
                    variant: AppButtonVariant.danger,
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).maybePop();
                      bloc.add(RoomExpenseDeleted(expenseId: expense.id));
                    },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _openExpenseFormSheet(
    BuildContext context,
    Room room,
    bool hasPaidSettlement, {
    Expense? existing,
  }) {
    if (hasPaidSettlement && existing != null) {
      KeoToast.show(context, 'Không thể sửa khoản chi khi đã có thanh toán PAID.');

      return;
    }

    final titleController = TextEditingController(text: existing?.title ?? '');
    final amountController = TextEditingController(text: existing?.totalAmount.toString() ?? '');
    final noteController = TextEditingController(text: existing?.note ?? '');
    final members = room.members;
    var payerId =
        existing?.payers.firstOrNull?.membershipId ??
        (state.myMembershipId.isNotEmpty ? state.myMembershipId : (members.firstOrNull?.id ?? ''));
    final selectedParticipants = <String>{
      if (existing != null)
        ...existing.shares.map((s) => s.membershipId)
      else
        ...members.map((m) => m.id),
    };

    showKeoBottomSheet<void>(
      context: context,
      title: existing == null ? 'Ghi một khoản chi' : 'Điều chỉnh khoản chi',
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final colors = AppColors.of(sheetContext);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                title: 'Tên khoản chi',
                hintText: 'Ví dụ: Cà phê sáng',
                controller: titleController,
              ),
              SizedBox(height: Dimens.d12.responsive()),
              AppTextField(
                title: 'Tổng số tiền (VND)',
                hintText: '280000',
                controller: amountController,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: Dimens.d12.responsive()),
              Text('Ai đã trả?', style: AppTextStyles.tinyStrong(color: colors.primaryTextColor)),
              SizedBox(height: Dimens.d8.responsive()),
              AppFilterChips<String>(
                wrap: true,
                items: members
                    .map(
                      (m) => AppFilterChipItem<String>(
                        value: m.id,
                        label: m.displayName,
avatarName: m.displayName,
                      ),
                    )
                    .toList(growable: false),
                selectedValue: payerId,
                onSelected: (id) => setSheetState(() => payerId = id),
              ),
              SizedBox(height: Dimens.d12.responsive()),
              Text(
                'Chia đều cho (${selectedParticipants.length} người)',
                style: AppTextStyles.tinyStrong(color: colors.primaryTextColor),
              ),
              SizedBox(height: Dimens.d8.responsive()),
              for (final member in members) ...[
                AppChoiceTile(
                  title: member.displayName,
                  selected: selectedParticipants.contains(member.id),
                  onChanged: (_) {
                    setSheetState(() {
                      if (selectedParticipants.contains(member.id)) {
                        selectedParticipants.remove(member.id);
                      } else {
                        selectedParticipants.add(member.id);
                      }
                    });
                  },
                ),
                SizedBox(height: Dimens.d6.responsive()),
              ],
              SizedBox(height: Dimens.d10.responsive()),
              AppTextField(title: 'Ghi chú (tùy chọn)', controller: noteController, maxLines: 2),
              SizedBox(height: Dimens.d16.responsive()),
              AppButton(
                label: existing == null ? 'Lưu khoản chi' : 'Cập nhật khoản chi',
                variant: AppButtonVariant.primary,
                isExpanded: true,
                onPressed: () {
                  final title = titleController.text.trim();
                  final total = int.tryParse(amountController.text.trim()) ?? 0;
                  if (title.isEmpty ||
                      total <= 0 ||
                      payerId.isEmpty ||
                      selectedParticipants.isEmpty) {
                    KeoToast.show(
                      sheetContext,
                      'Nhập tên khoản chi, số tiền > 0 và ít nhất 1 người chia.',
                    );

                    return;
                  }
                  final sortedIds = selectedParticipants.toList()..sort();
                  final base = total ~/ sortedIds.length;
                  final rem = total % sortedIds.length;
                  final shares = [
                    for (var i = 0; i < sortedIds.length; i++)
                      ExpenseAllocation(
                        membershipId: sortedIds[i],
                        amount: base + (i < rem ? 1 : 0),
                      ),
                  ];

                  bloc.add(
                    RoomExpenseSaved(
                      expenseId: existing?.id,
                      title: title,
                      totalAmount: total,
                      payers: [ExpenseAllocation(membershipId: payerId, amount: total)],
                      shares: shares,
                      note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
                    ),
                  );
                  Navigator.of(sheetContext).maybePop();
                },
              ),
            ],
          );
        },
      ),
    );
  }

  String _cash(int amount) {
    final raw = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final posFromEnd = raw.length - i;
      if (i > 0 && posFromEnd % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(raw[i]);
    }

    return '${buffer.toString()}đ';
  }
}

class _SuggestedTransferRow extends StatelessWidget {
  const _SuggestedTransferRow({
    required this.transfer,
    required this.isMyDebt,
    required this.showDivider,
    required this.onRecordPaid,
  });

  final SuggestedTransfer transfer;
  final bool isMyDebt;
  final bool showDivider;
  final VoidCallback onRecordPaid;

  @override
  Widget build(BuildContext context) {
    return AppListRow(
      leading: AppAvatar(name: transfer.from, size: AppAvatarSize.small),
      title: '${transfer.from} → ${transfer.to}',
      subtitle: '${transfer.amount}đ',
      showDivider: showDivider,
      trailing: isMyDebt
          ? AppButton(
              label: 'Ghi đã chuyển',
              variant: AppButtonVariant.soft,
              size: AppButtonSize.small,
              onPressed: onRecordPaid,
            )
          : null,
    );
  }
}
