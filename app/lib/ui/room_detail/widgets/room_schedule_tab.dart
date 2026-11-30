import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app.dart';
import '../bloc/room_detail_bloc.dart';
import '../bloc/room_detail_event.dart';
import '../bloc/room_detail_state.dart';

class RoomScheduleTab extends StatefulWidget {
  const RoomScheduleTab({
    required this.state,
    required this.bloc,
    super.key,
  });

  final RoomDetailState state;
  final RoomDetailBloc bloc;

  @override
  State<RoomScheduleTab> createState() => _RoomScheduleTabState();
}

class _RoomScheduleTabState extends State<RoomScheduleTab> {
  late final TextEditingController _pickupController;
  late final TextEditingController _seatsController;
  late final TextEditingController _budgetMinController;
  late final TextEditingController _budgetMaxController;
  late final TextEditingController _prefsController;
  bool _hasVehicle = false;

  @override
  void initState() {
    super.initState();
    _pickupController = TextEditingController();
    _seatsController = TextEditingController(text: '0');
    _budgetMinController = TextEditingController();
    _budgetMaxController = TextEditingController();
    _prefsController = TextEditingController();
    _syncFromState();
  }

  @override
  void didUpdateWidget(covariant RoomScheduleTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.collaboration != widget.state.collaboration ||
        oldWidget.state.room?.member?.id != widget.state.room?.member?.id) {
      _syncFromState();
    }
  }

  void _syncFromState() {
    final myId = widget.state.myMembershipId;
    final collab = widget.state.collaboration;
    if (collab == null || myId.isEmpty) {
      return;
    }
    final myRide = collab.rides.where((r) => r.membershipId == myId).firstOrNull;
    if (myRide != null) {
      _hasVehicle = myRide.hasVehicle;
      _seatsController.text = myRide.seatsAvailable.toString();
      _pickupController.text = myRide.pickupArea ?? '';
    }
    final myPref = collab.preferences.where((p) => p.membershipId == myId).firstOrNull;
    if (myPref != null) {
      _budgetMinController.text = myPref.budgetMin?.toString() ?? '';
      _budgetMaxController.text = myPref.budgetMax?.toString() ?? '';
      _prefsController.text = myPref.preferences ?? '';
    }
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _seatsController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    _prefsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.state.room!;
    final collab = widget.state.collaboration;
    final colors = AppColors.of(context);
    final myId = widget.state.myMembershipId;
    final myAttendance = collab?.attendance
            .where((a) => a.membershipId == myId)
            .firstOrNull
            ?.status ??
        AttendanceStatus.maybe;
    final goingCount = collab?.attendance
            .where((a) => a.status == AttendanceStatus.going)
            .length ??
        0;
    final vehicles =
        collab?.rides.where((r) => r.hasVehicle).toList(growable: false) ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: AppSectionHeader(
                title: 'Hẹn lúc nào, đi với ai?',
                subtitle: 'Chọn nhiều giờ bạn đi được. Chỉ hiện tổng, không lộ phiếu riêng.',
              ),
            ),
            if (widget.state.isOpen)
              AppButton(
                label: 'Góp giờ',
                leadingIcon: KeoIconType.plus,
                variant: AppButtonVariant.soft,
                size: AppButtonSize.small,
                onPressed: () => _pickAndAddSlot(context),
              ),
          ],
        ),
        SizedBox(height: Dimens.d12.responsive()),
        if (room.availabilitySlots.isEmpty)
          AppEmptyState(
            icon: KeoIconType.clock,
            title: 'Chưa có giờ hẹn',
            description: 'Cùng góp một vài khung giờ rồi chọn giờ phù hợp.',
            action: widget.state.isOpen
                ? AppButton(
                    label: 'Thêm khung giờ',
                    variant: AppButtonVariant.soft,
                    onPressed: () => _pickAndAddSlot(context),
                  )
                : null,
          )
        else
          for (final slot in room.availabilitySlots) ...[
            AppChoiceTile(
              title: _formatSlot(slot.startsAt),
              subtitle:
                  '${slot.availableCount} người chọn${slot.selected ? ' · Giờ đã thống nhất' : ''}',
              selected: slot.availableByMe,
              onChanged: widget.state.isOpen
                  ? (_) => widget.bloc.add(RoomMyAvailabilityToggled(slotId: slot.id))
                  : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: 'Thảo luận (${slot.comments.length})',
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.small,
                    onPressed: () => _openSlotCommentsSheet(context, slot),
                  ),
                  if (widget.state.isHost && widget.state.isOpen && !slot.selected)
                    AppButton(
                      label: 'Chọn giờ này',
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.small,
                      onPressed: () => widget.bloc.add(
                        RoomAvailabilitySlotSelected(slotId: slot.id),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: Dimens.d10.responsive()),
          ],
        SizedBox(height: Dimens.d12.responsive()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bạn có tham gia không?',
                style: AppTextStyles.h3(color: colors.primaryTextColor),
              ),
              SizedBox(height: Dimens.d12.responsive()),
              AppFilterChips<AttendanceStatus>(
                wrap: true,
                items: const [
                  AppFilterChipItem(value: AttendanceStatus.going, label: 'Mình sẽ đi'),
                  AppFilterChipItem(value: AttendanceStatus.maybe, label: 'Đang cân nhắc'),
                  AppFilterChipItem(value: AttendanceStatus.notGoing, label: 'Hẹn dịp khác'),
                  AppFilterChipItem(value: AttendanceStatus.onTheWay, label: 'Đang trên đường'),
                  AppFilterChipItem(value: AttendanceStatus.arrived, label: 'Đã tới'),
                ],
                selectedValue: myAttendance,
                onSelected: (status) =>
                    widget.bloc.add(RoomAttendanceUpdated(status: status)),
              ),
              SizedBox(height: Dimens.d10.responsive()),
              Text(
                '$goingCount người xác nhận đi · chưa chọn không tự tính là từ chối.',
                style: AppTextStyles.tiny(color: colors.secondaryTextColor),
              ),
            ],
          ),
        ),
        SizedBox(height: Dimens.d14.responsive()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Đi cùng nhau cho tiện',
                style: AppTextStyles.h3(color: colors.primaryTextColor),
              ),
              SizedBox(height: Dimens.d10.responsive()),
              if (vehicles.isEmpty)
                Text(
                  'Chưa ai đăng ký xe. Bạn có thể bổ sung bên dưới.',
                  style: AppTextStyles.sub(color: colors.secondaryTextColor),
                )
              else
                for (final ride in vehicles)
                  AppListRow(
                    leading: AppAvatar(name: ride.displayName, size: AppAvatarSize.small),
                    title: '${ride.displayName} · ${ride.seatsAvailable} chỗ trống',
                    subtitle: ride.pickupArea?.isNotEmpty ?? false
                        ? ride.pickupArea
                        : 'Chưa chọn khu vực đón',
                    trailing: KeoIcon(
                      KeoIconType.car,
                      size: Dimens.d20.responsive(),
                      color: colors.primaryColor,
                    ),
                  ),
              SizedBox(height: Dimens.d12.responsive()),
              AppChoiceTile(
                title: 'Mình có phương tiện',
                subtitle: 'Thông tin được chia sẻ trong phòng.',
                selected: _hasVehicle,
                onChanged: (_) {
                  setState(() {
                    _hasVehicle = !_hasVehicle;
                  });
                },
              ),
              SizedBox(height: Dimens.d10.responsive()),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      title: 'Số chỗ trống',
                      controller: _seatsController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(width: Dimens.d10.responsive()),
                  Expanded(
                    child: AppTextField(
                      title: 'Khu vực đón',
                      hintText: 'Ví dụ: Quận 3',
                      controller: _pickupController,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Dimens.d12.responsive()),
              AppButton(
                label: 'Lưu thông tin đi lại',
                variant: AppButtonVariant.soft,
                isExpanded: true,
                onPressed: () {
                  final seats = int.tryParse(_seatsController.text.trim()) ?? 0;
                  widget.bloc.add(
                    RoomRideUpdated(
                      hasVehicle: _hasVehicle,
                      seatsAvailable: seats.clamp(0, 20),
                      pickupArea: _pickupController.text.trim().isEmpty
                          ? null
                          : _pickupController.text.trim(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: Dimens.d14.responsive()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ngân sách & sở thích của tôi',
                style: AppTextStyles.h3(color: colors.primaryTextColor),
              ),
              SizedBox(height: Dimens.d10.responsive()),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      title: 'Thấp nhất (VND)',
                      hintText: 'Chưa đặt',
                      controller: _budgetMinController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(width: Dimens.d10.responsive()),
                  Expanded(
                    child: AppTextField(
                      title: 'Cao nhất (VND)',
                      hintText: 'Chưa đặt',
                      controller: _budgetMaxController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Dimens.d10.responsive()),
              AppTextField(
                title: 'Mình thích hoặc cần lưu ý',
                controller: _prefsController,
                maxLines: 3,
              ),
              SizedBox(height: Dimens.d12.responsive()),
              AppButton(
                label: 'Lưu lựa chọn của tôi',
                variant: AppButtonVariant.soft,
                isExpanded: true,
                onPressed: () {
                  widget.bloc.add(
                    RoomPreferencesUpdated(
                      budgetMin: int.tryParse(_budgetMinController.text.trim()),
                      budgetMax: int.tryParse(_budgetMaxController.text.trim()),
                      preferences: _prefsController.text.trim().isEmpty
                          ? null
                          : _prefsController.text.trim(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: Dimens.d14.responsive()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Để không quên cuộc hẹn',
                style: AppTextStyles.h3(color: colors.primaryTextColor),
              ),
              SizedBox(height: Dimens.d6.responsive()),
              Text(
                (widget.state.calendarLink?.eventId?.isNotEmpty ?? false)
                    ? 'Đã liên kết sự kiện: ${widget.state.calendarLink!.eventId}'
                    : 'Sao chép nội dung sự kiện .ics hoặc lưu mã liên kết lịch của bạn.',
                style: AppTextStyles.sub(color: colors.secondaryTextColor),
              ),
              SizedBox(height: Dimens.d12.responsive()),
              AppButton(
                label: 'Sao chép lịch .ics',
                leadingIcon: KeoIconType.download,
                variant: AppButtonVariant.outline,
                isExpanded: true,
                onPressed: () async {
                  final ics = _buildIcsContent(room);
                  await Clipboard.setData(ClipboardData(text: ics));
                  if (context.mounted) {
                    KeoToast.show(context, 'Đã sao chép nội dung lịch .ics vào bộ nhớ tạm.');
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickAndAddSlot(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(2032),
    );
    if (date == null || !context.mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 19, minute: 0),
    );
    if (time == null || !context.mounted) {
      return;
    }
    final local = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    widget.bloc.add(
      RoomAvailabilitySlotAdded(startsAt: local.toUtc().toIso8601String()),
    );
  }

  void _openSlotCommentsSheet(BuildContext context, AvailabilitySlot slot) {
    final controller = TextEditingController();
    showKeoBottomSheet<void>(
      context: context,
      title: 'Thảo luận khung giờ ẩn tên',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final comment in slot.comments)
            CommentItem(
              authorName: comment.writtenByMe ? 'Bạn' : 'Thành viên ẩn tên',
              text: comment.content,
            ),
          if (slot.comments.isEmpty)
            const AppCallout(
              message: 'Chưa có ý kiến nào cho khung giờ này.',
              tone: AppCalloutTone.infoGreen,
            ),
          if (widget.state.isOpen) ...[
            SizedBox(height: Dimens.d12.responsive()),
            AppTextField(
              title: 'Ý kiến về khung giờ',
              controller: controller,
              maxLines: 2,
            ),
            SizedBox(height: Dimens.d12.responsive()),
            AppButton(
              label: 'Gửi thảo luận ẩn tên',
              variant: AppButtonVariant.primary,
              isExpanded: true,
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) {
                  return;
                }
                widget.bloc.add(
                  RoomAvailabilityCommentAdded(slotId: slot.id, content: text),
                );
                Navigator.of(context, rootNavigator: true).maybePop();
              },
            ),
          ],
        ],
      ),
    );
  }

  String _formatSlot(String? raw) {
    final dt = raw == null ? null : DateTime.tryParse(raw);
    if (dt == null) {
      return raw != null && raw.isNotEmpty ? raw : 'Khung giờ';
    }
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');

    return '$d/$m/${local.year} · $h:$min';
  }

  String _buildIcsContent(Room room) {
    final summary = room.name.isEmpty ? 'Keo hen' : room.name;
    final location = room.region ?? '';

    return [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//LetsPlay Keo//VI',
      'BEGIN:VEVENT',
      'UID:${room.id}@keo.local',
      'SUMMARY:$summary',
      'LOCATION:$location',
      'END:VEVENT',
      'END:VCALENDAR',
    ].join('\r\n');
  }
}
