import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/room_detail_bloc.dart';
import '../bloc/room_detail_event.dart';
import '../bloc/room_detail_state.dart';
import 'room_hero_header.dart';

class RoomMembersTab extends StatelessWidget {
  const RoomMembersTab({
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
    final myId = state.myMembershipId;
    final attendanceMap = {
      for (final item in state.collaboration?.attendance ?? const <MemberAttendance>[])
        item.membershipId: item.status,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppSectionHeader(
                title: 'Những người trong kèo',
                subtitle: '${room.members.length} thành viên · tham gia phòng không tự thành bạn bè.',
              ),
            ),
            AppButton(
              label: 'Mời bạn',
              leadingIcon: KeoIconType.link,
              variant: AppButtonVariant.soft,
              size: AppButtonSize.small,
              onPressed: () => showInviteCodeSheet(context, room.inviteCode),
            ),
          ],
        ),
        SizedBox(height: Dimens.d14.responsive()),
        AppCard(
          padding: EdgeInsets.symmetric(horizontal: Dimens.d16.responsive()),
          child: Column(
            children: [
              for (var i = 0; i < room.members.length; i++) ...[
                _MemberRow(
                  member: room.members[i],
                  isMe: room.members[i].id == myId,
                  isOnline: state.onlineMembershipIds.contains(room.members[i].id),
                  isGoing: attendanceMap[room.members[i].id] == AttendanceStatus.going,
                  canManage: state.isHost && room.members[i].id != myId,
                  showDivider: i < room.members.length - 1,
                  onRemove: () => _confirmRemoveMember(context, room.members[i]),
                ),
              ],
            ],
          ),
        ),
        if (state.isLoggedIn) ...[
          SizedBox(height: Dimens.d16.responsive()),
          AppButton(
            label: 'Lưu kèo khách vào tài khoản',
            leadingIcon: KeoIconType.link,
            variant: AppButtonVariant.soft,
            isExpanded: true,
            onPressed: () => bloc.add(const RoomClaimed()),
          ),
        ],
        SizedBox(height: Dimens.d20.responsive()),
        Container(
          padding: EdgeInsets.all(Dimens.d16.responsive()),
          decoration: BoxDecoration(
            color: colors.dangerSurfaceColor,
            borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
            border: Border.all(color: colors.dangerBorderColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Rời phòng sẽ mất quyền album; ảnh bạn đã góp vẫn ở lại. Bạn quản lý và xóa ảnh của mình từ thư viện.',
                style: AppTextStyles.sub(color: colors.onPeachColor),
              ),
              SizedBox(height: Dimens.d12.responsive()),
              AppButton(
                label: 'Rời phòng',
                variant: AppButtonVariant.danger,
                isExpanded: true,
                onPressed: () => _confirmLeaveRoom(context),
              ),
              if (state.isHost && state.isOpen) ...[
                SizedBox(height: Dimens.d10.responsive()),
                AppButton(
                  label: 'Kết thúc kèo',
                  variant: AppButtonVariant.outline,
                  isExpanded: true,
                  onPressed: () => bloc.add(const RoomEnded()),
                ),
              ],
              if (state.isHost && room.status == RoomStatus.ended) ...[
                SizedBox(height: Dimens.d10.responsive()),
                AppButton(
                  label: 'Mở lại kèo',
                  variant: AppButtonVariant.soft,
                  isExpanded: true,
                  onPressed: () => bloc.add(const RoomReopened()),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _confirmRemoveMember(BuildContext context, RoomMember member) {
    showKeoBottomSheet<void>(
      context: context,
      title: 'Mời thành viên ra khỏi phòng',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCallout(
            message:
                '${member.displayName} mất quyền nhóm. Ảnh họ đã góp vẫn giữ trong thư viện cá nhân.',
            tone: AppCalloutTone.warningPeach,
          ),
          SizedBox(height: Dimens.d16.responsive()),
          AppButton(
            label: 'Xác nhận mời ra',
            variant: AppButtonVariant.danger,
            isExpanded: true,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).maybePop();
              bloc.add(RoomMemberRemoved(membershipId: member.id));
            },
          ),
        ],
      ),
    );
  }

  void _confirmLeaveRoom(BuildContext context) {
    showKeoBottomSheet<void>(
      context: context,
      title: 'Rời phòng',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppCallout(
            message:
                'Bạn mất quyền nội dung nhóm, còn ảnh của bạn vẫn ở thư viện. Nếu bạn là chủ phòng, hãy kết thúc hoặc chuyển quyền trước.',
            tone: AppCalloutTone.warningPeach,
          ),
          SizedBox(height: Dimens.d16.responsive()),
          AppButton(
            label: 'Xác nhận rời phòng',
            variant: AppButtonVariant.danger,
            isExpanded: true,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).maybePop();
              bloc.add(const RoomLeft());
            },
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.isMe,
    required this.isOnline,
    required this.isGoing,
    required this.canManage,
    required this.showDivider,
    required this.onRemove,
  });

  final RoomMember member;
  final bool isMe;
  final bool isOnline;
  final bool isGoing;
  final bool canManage;
  final bool showDivider;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final roleLabel = member.role == RoomRole.host ? 'Chủ phòng' : 'Thành viên';
    final statusParts = [
      roleLabel,
      if (isGoing) 'Đã xác nhận đi',
      if (isOnline) 'Đang online',
    ];

    return AppListRow(
      leading: AppAvatar(name: member.displayName),
      title: '${member.displayName}${isMe ? ' · Bạn' : ''}',
      subtitle: statusParts.join(' · '),
      showDivider: showDivider,
      trailing: canManage
          ? AppButton(
              label: 'Mời ra',
              variant: AppButtonVariant.danger,
              size: AppButtonSize.small,
              onPressed: onRemove,
            )
          : null,
    );
  }
}
