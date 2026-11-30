import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import 'bloc/notifications_bloc.dart';
import 'bloc/notifications_event.dart';
import 'bloc/notifications_state.dart';

@RoutePage()
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState
    extends BasePageState<NotificationsPage, NotificationsBloc> {
  @override
  void initState() {
    super.initState();
    bloc.add(const NotificationsInitiated());
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return BlocListener<NotificationsBloc, NotificationsState>(
      listenWhen: (previous, current) =>
          previous.toastMessage != current.toastMessage && current.toastMessage.isNotEmpty,
      listener: (context, state) {
        KeoToast.show(context, state.toastMessage);
        bloc.add(const NotificationsFeedbackCleared());
      },
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Thông báo',
        leadingIcon: LeadingIcon.back,
      ),
      body: SafeArea(
        child: BlocBuilder<NotificationsBloc, NotificationsState>(
          buildWhen: (previous, current) =>
              previous.isLoading != current.isLoading ||
              previous.isSubmitting != current.isSubmitting ||
              previous.errorMessage != current.errorMessage ||
              previous.notifications != current.notifications ||
              previous.incomingRequests != current.incomingRequests ||
              previous.filter != current.filter,
          builder: (context, state) {
            if (state.isLoading &&
                state.notifications.isEmpty &&
                state.incomingRequests.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage.isNotEmpty &&
                state.notifications.isEmpty &&
                state.incomingRequests.isEmpty) {
              return SingleChildScrollView(
                padding: EdgeInsets.all(Dimens.d20.responsive()),
                child: AppEmptyState(
                  icon: KeoIconType.bell,
                  title: 'Chưa tải được thông báo',
                  description: state.errorMessage,
                  action: AppButton(
                    label: 'Thử lại',
                    onPressed: () => bloc.add(const NotificationsInitiated()),
                  ),
                ),
              );
            }

            final filtered = state.filteredNotifications;

            return RefreshIndicator(
              onRefresh: () async {
                bloc.add(const NotificationsRefreshed());
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  Dimens.d20.responsive(),
                  Dimens.d12.responsive(),
                  Dimens.d20.responsive(),
                  Dimens.d32.responsive(),
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppFilterChips<NotificationsFilter>(
                          items: NotificationsFilter.values
                              .map(
                                (f) => AppFilterChipItem<NotificationsFilter>(
                                  value: f,
                                  label: f == NotificationsFilter.unread &&
                                          state.unreadCount > 0
                                      ? '${f.label} (${state.unreadCount})'
                                      : f.label,
                                ),
                              )
                              .toList(growable: false),
                          selectedValue: state.filter,
                          onSelected: (f) =>
                              bloc.add(NotificationsFilterChanged(filter: f)),
                        ),
                      ),
                      if (state.unreadCount > 0) ...[
                        SizedBox(width: Dimens.d8.responsive()),
                        AppButton(
                          label: 'Đánh dấu đã đọc',
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.small,
                          onPressed: state.isSubmitting
                              ? null
                              : () => bloc.add(const NotificationsAllMarkedRead()),
                        ),
                      ],
                    ],
                  ),
                  if (state.incomingRequests.isNotEmpty) ...[
                    SizedBox(height: Dimens.d18.responsive()),
                    AppSectionHeader(
                      title: 'Lời mời kết bạn (${state.incomingRequests.length})',
                    ),
                    SizedBox(height: Dimens.d10.responsive()),
                    AppCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimens.d16.responsive(),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < state.incomingRequests.length; i++)
                            AppListRow(
                              leading: AppAvatar(
                                name: state.incomingRequests[i].senderDisplayName,
                              ),
                              title: state.incomingRequests[i].senderDisplayName,
                              subtitle: 'Muốn kết bạn với bạn',
                              showDivider: i < state.incomingRequests.length - 1,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppButton(
                                    label: 'Từ chối',
                                    variant: AppButtonVariant.outline,
                                    size: AppButtonSize.small,
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => bloc.add(
                                              NotificationFriendRequestResponded(
                                                requestId:
                                                    state.incomingRequests[i].id,
                                                accept: false,
                                              ),
                                            ),
                                  ),
                                  SizedBox(width: Dimens.d6.responsive()),
                                  AppButton(
                                    label: 'Chấp nhận',
                                    variant: AppButtonVariant.soft,
                                    size: AppButtonSize.small,
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => bloc.add(
                                              NotificationFriendRequestResponded(
                                                requestId:
                                                    state.incomingRequests[i].id,
                                                accept: true,
                                              ),
                                            ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: Dimens.d18.responsive()),
                  if (filtered.isEmpty)
                    const AppEmptyState(
                      icon: KeoIconType.bell,
                      title: 'Chưa có thông báo',
                      description:
                          'Các cập nhật từ kèo và khoảnh khắc của bạn sẽ xuất hiện tại đây.',
                    )
                  else
                    AppCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimens.d16.responsive(),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < filtered.length; i++)
                            _NotificationRow(
                              item: filtered[i],
                              colors: colors,
                              showDivider: i < filtered.length - 1,
                              onTap: () {
                                bloc.add(
                                  NotificationRoomMarkedRead(
                                    roomId: filtered[i].roomId,
                                  ),
                                );
                                navigator.push(
                                  AppRouteInfo.roomDetail(
                                    roomId: filtered[i].roomId,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.colors,
    required this.showDivider,
    required this.onTap,
  });

  final AggregatedNotification item;
  final AppColors colors;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconType = item.type.toUpperCase().contains('PHOTO') ||
            item.type.toUpperCase().contains('ALBUM')
        ? KeoIconType.gallery
        : KeoIconType.rooms;
    final subtitleParts = <String>[
      if (item.body.isNotEmpty) item.body,
      if (item.createdAt != null) _ago(item.createdAt!),
    ];

    return AppListRow(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            backgroundColor: colors.paleGreenColor,
            child: KeoIcon(
              iconType,
              size: Dimens.d18.responsive(),
              color: colors.primaryColor,
            ),
          ),
          if (!item.read)
            Positioned(
              right: -Dimens.d2.responsive(),
              top: -Dimens.d2.responsive(),
              child: const AppBadge(),
            ),
        ],
      ),
      title: item.title,
      subtitle: subtitleParts.join(' · '),
      statusPill: item.roomName.isNotEmpty
          ? AppPill(
              label: item.roomName,
              tone: item.read ? AppPillTone.neutral : AppPillTone.green,
            )
          : null,
      showChevron: true,
      showDivider: showDivider,
      onTap: onTap,
    );
  }

  String _ago(DateTime dt) {
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inMinutes < 1) {
      return 'Vừa xong';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} phút';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} giờ';
    }

    return '${diff.inDays} ngày';
  }
}
