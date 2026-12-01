import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import 'bloc/rooms_bloc.dart';
import 'bloc/rooms_event.dart';
import 'bloc/rooms_state.dart';

@RoutePage()
class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends BasePageState<RoomsPage, RoomsBloc> {
  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  void _loadRooms() {
    bloc.add(const RoomsPageInitiated());
  }

  Future<void> _openRoomPreview() async {
    await navigator.push(const AppRouteInfo.roomPreview());
    if (mounted) {
      bloc.add(const RoomsRefreshed());
    }
  }

  Future<void> _openRoomDetail(String roomId) async {
    await navigator.push(AppRouteInfo.roomDetail(roomId: roomId));
    if (mounted) {
      bloc.add(const RoomsRefreshed());
    }
  }

  Future<void> _openCreateRoomSheet() async {
    final nameController = TextEditingController();
    final displayNameController = TextEditingController(
      text: bloc.state.defaultDisplayName.isEmpty ? 'Mình' : bloc.state.defaultDisplayName,
    );
    final regionController = TextEditingController();
    DateTime? selectedDate;
    TimeOfDay? selectedTime;

    await showKeoBottomSheet<void>(
      context: context,
      title: 'Bắt đầu một kèo mới',
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final colors = AppColors.of(sheetContext);

          String formatDate(DateTime date) {
            final month = date.month.toString().padLeft(2, '0');
            final day = date.day.toString().padLeft(2, '0');

            return '${date.year}-$month-$day';
          }

          String formatTime(TimeOfDay time) {
            final hour = time.hour.toString().padLeft(2, '0');
            final minute = time.minute.toString().padLeft(2, '0');

            return '$hour:$minute:00';
          }

          return BlocProvider.value(
            value: bloc,
            child: BlocConsumer<RoomsBloc, RoomsState>(
              listenWhen: (previous, current) =>
                  previous.createdRoomId != current.createdRoomId && current.createdRoomId != null,
              listener: (context, state) {
                Navigator.of(sheetContext).maybePop();
              },
              buildWhen: (previous, current) =>
                  previous.isCreating != current.isCreating ||
                  previous.createErrorMessage != current.createErrorMessage,
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Tạo phòng mới để bạn bè cùng góp ý tưởng, chọn giờ và chia tiền.',
                      style: AppTextStyles.sub(color: colors.secondaryTextColor),
                    ),
                    SizedBox(height: Dimens.d16.responsive()),
                    AppTextField(
                      title: 'Tên kèo',
                      hintText: 'Ví dụ: Một tối thứ Sáu cùng nhau',
                      controller: nameController,
                      readOnly: state.isCreating,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(height: Dimens.d12.responsive()),
                    AppTextField(
                      title: 'Tên hiển thị của bạn',
                      hintText: 'Ví dụ: Minh Anh',
                      controller: displayNameController,
                      readOnly: state.isCreating,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(height: Dimens.d12.responsive()),
                    AppTextField(
                      title: 'Khu vực hẹn (tùy chọn)',
                      hintText: 'Ví dụ: Quận 3, TP. Hồ Chí Minh',
                      controller: regionController,
                      prefixKeoIcon: KeoIconType.pin,
                      readOnly: state.isCreating,
                      textInputAction: TextInputAction.done,
                    ),
                    SizedBox(height: Dimens.d12.responsive()),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: selectedDate == null
                                ? 'Chọn ngày'
                                : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                            leadingIcon: KeoIconType.rooms,
                            variant: AppButtonVariant.soft,
                            size: AppButtonSize.small,
                            onPressed: state.isCreating
                                ? null
                                : () async {
                                    final picked = await showDatePicker(
                                      context: sheetContext,
                                      initialDate: selectedDate ?? DateTime.now(),
                                      firstDate: DateTime(2024),
                                      lastDate: DateTime(2032),
                                    );
                                    if (picked != null) {
                                      setSheetState(() {
                                        selectedDate = picked;
                                      });
                                    }
                                  },
                          ),
                        ),
                        SizedBox(width: Dimens.d8.responsive()),
                        Expanded(
                          child: AppButton(
                            label: selectedTime == null
                                ? 'Chọn giờ'
                                : '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}',
                            leadingIcon: KeoIconType.clock,
                            variant: AppButtonVariant.soft,
                            size: AppButtonSize.small,
                            onPressed: state.isCreating
                                ? null
                                : () async {
                                    final picked = await showTimePicker(
                                      context: sheetContext,
                                      initialTime:
                                          selectedTime ?? const TimeOfDay(hour: 19, minute: 0),
                                    );
                                    if (picked != null) {
                                      setSheetState(() {
                                        selectedTime = picked;
                                      });
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                    if (state.createErrorMessage.isNotEmpty) ...[
                      SizedBox(height: Dimens.d12.responsive()),
                      AppCallout(
                        message: state.createErrorMessage,
                        tone: AppCalloutTone.warningPeach,
                        icon: KeoIconType.info,
                      ),
                    ],
                    SizedBox(height: Dimens.d20.responsive()),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Để sau',
                            variant: AppButtonVariant.outline,
                            onPressed: state.isCreating
                                ? null
                                : () => Navigator.of(sheetContext).maybePop(),
                          ),
                        ),
                        SizedBox(width: Dimens.d8.responsive()),
                        Expanded(
                          child: AppButton(
                            label: state.isCreating ? 'Đang tạo…' : 'Tạo kèo',
                            variant: AppButtonVariant.primary,
                            isLoading: state.isCreating,
                            onPressed: state.isCreating
                                ? null
                                : () {
                                    bloc.add(
                                      RoomsCreateSubmitted(
                                        roomName: nameController.text,
                                        displayName: displayNameController.text,
                                        region: regionController.text,
                                        eventDate: selectedDate == null
                                            ? null
                                            : formatDate(selectedDate!),
                                        eventTime: selectedTime == null
                                            ? null
                                            : formatTime(selectedTime!),
                                      ),
                                    );
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
    nameController.dispose();
    displayNameController.dispose();
    regionController.dispose();
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return BlocListener<RoomsBloc, RoomsState>(
      listenWhen: (previous, current) =>
          previous.createdRoomId != current.createdRoomId && current.createdRoomId != null,
      listener: (context, state) {
        final roomId = state.createdRoomId;
        if (roomId == null) {
          return;
        }
        bloc.add(const RoomsNavigationHandled());
        KeoToast.show(context, 'Đã tạo kèo mới.');
        _openRoomDetail(roomId);
      },
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: colors.backgroundColor,
        statusBarIconBrightness: Theme.of(context).brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: CommonScaffold(
        appBar: const MainTabAppBar(title: 'Kèo của mình'),
        body: SafeArea(
          top: false,
          bottom: false,
          child: BlocBuilder<RoomsBloc, RoomsState>(
            buildWhen: (previous, current) =>
                previous.isLoading != current.isLoading ||
                previous.errorMessage != current.errorMessage ||
                previous.rooms != current.rooms ||
                previous.filter != current.filter,
            builder: (context, state) {
              final filtered = state.filteredRooms;

              return RefreshIndicator(
                onRefresh: () async {
                  bloc.add(const RoomsRefreshed());
                },
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    Dimens.d20.responsive(),
                    Dimens.d12.responsive(),
                    Dimens.d20.responsive(),
                    FloatingBottomNav.scrollBottomPadding(context),
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<RoomsFilter>(
                              value: state.filter,
                              isExpanded: true,
                              style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                              dropdownColor: colors.paperColor,
                              items: RoomsFilter.values
                                  .map((filter) {
                                    final count = state
                                        .copyWith(filter: filter)
                                        .filteredRooms
                                        .length;
                                    final label = filter == RoomsFilter.open
                                        ? 'Đang hoạt động'
                                        : filter.label;
                                    return DropdownMenuItem(
                                      value: filter,
                                      child: Text(
                                        '$label ($count)',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  })
                                  .toList(growable: false),
                              onChanged: (filter) {
                                if (filter != null) {
                                  bloc.add(RoomsFilterChanged(filter: filter));
                                }
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: Dimens.d8.responsive()),
                        AppButton(
                          label: 'Nhập mã',
                          leadingIcon: KeoIconType.link,
                          variant: AppButtonVariant.outline,
                          size: AppButtonSize.small,
                          onPressed: _openRoomPreview,
                        ),
                        SizedBox(width: Dimens.d8.responsive()),
                        IconButton.filled(
                          tooltip: 'Tạo kèo mới',
                          style: IconButton.styleFrom(
                            backgroundColor: colors.primaryColor,
                            fixedSize: Size.square(Dimens.d48.responsive()),
                          ),
                          onPressed: _openCreateRoomSheet,
                          icon: KeoIcon(KeoIconType.plus, color: colors.onPrimaryColor),
                        ),
                      ],
                    ),
                    SizedBox(height: Dimens.d16.responsive()),
                    if (state.isLoading && state.rooms.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: Dimens.d48.responsive()),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    else if (state.errorMessage.isNotEmpty && state.rooms.isEmpty)
                      AppEmptyState(
                        icon: KeoIconType.info,
                        title: 'Chưa tải được danh sách kèo',
                        description: state.errorMessage,
                        action: AppButton(label: 'Thử lại', onPressed: _loadRooms),
                      )
                    else if (filtered.isEmpty)
                      AppEmptyState(
                        icon: KeoIconType.rooms,
                        title: 'Chưa có kèo ở đây',
                        description: 'Tạo một cuộc hẹn hoặc nhập mã để tham gia cùng bạn bè.',
                        action: AppButton(
                          label: 'Tạo kèo',
                          leadingIcon: KeoIconType.plus,
                          variant: AppButtonVariant.primary,
                          onPressed: _openCreateRoomSheet,
                        ),
                      )
                    else
                      for (var i = 0; i < filtered.length; i++) ...[
                        if (i > 0) SizedBox(height: Dimens.d16.responsive()),
                        RoomCard.fromAccountRoom(
                          room: filtered[i],
                          onTap: () => _openRoomDetail(filtered[i].id),
                        ),
                      ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
