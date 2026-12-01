import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import 'bloc/room_detail_bloc.dart';
import 'bloc/room_detail_event.dart';
import 'bloc/room_detail_state.dart';
import 'widgets/room_album_tab.dart';
import 'widgets/room_hero_header.dart';
import 'widgets/room_members_tab.dart';
import 'widgets/room_money_tab.dart';
import 'widgets/room_plan_tab.dart';
import 'widgets/room_schedule_tab.dart';

@RoutePage()
class RoomDetailPage extends StatefulWidget {
  const RoomDetailPage({required this.roomId, this.initialTab, super.key});

  final String roomId;
  final String? initialTab;

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends BasePageState<RoomDetailPage, RoomDetailBloc> {
  @override
  void initState() {
    super.initState();
    bloc.add(RoomDetailInitiated(roomId: widget.roomId, initialTab: widget.initialTab));
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return MultiBlocListener(
      listeners: [
        BlocListener<RoomDetailBloc, RoomDetailState>(
          listenWhen: (previous, current) =>
              previous.toastMessage != current.toastMessage && current.toastMessage.isNotEmpty,
          listener: (context, state) {
            KeoToast.show(context, state.toastMessage);
            bloc.add(const RoomDetailFeedbackCleared());
          },
        ),
        BlocListener<RoomDetailBloc, RoomDetailState>(
          listenWhen: (previous, current) =>
              previous.shouldPop != current.shouldPop && current.shouldPop,
          listener: (context, state) {
            // Leaving a room also closes its member/settings sheets.
            final pageRoute = ModalRoute.of(context);
            if (pageRoute != null) {
              Navigator.of(context, rootNavigator: true).popUntil((route) => route == pageRoute);
            }
            navigator.pop();
          },
        ),
      ],
      child: child,
    );
  }

  static const _tabs = [
    RoomDetailTab.plan,
    RoomDetailTab.ideas,
    RoomDetailTab.money,
    RoomDetailTab.album,
  ];

  void _openPanel(RoomDetailTab tab) {
    showKeoBottomSheet<void>(
      context: context,
      title: tab == RoomDetailTab.members ? 'Thành viên & kèo' : 'Hẹn giờ & đi cùng',
      child: BlocBuilder<RoomDetailBloc, RoomDetailState>(
        bloc: bloc,
        builder: (context, state) => tab == RoomDetailTab.members
            ? RoomMembersTab(state: state, bloc: bloc)
            : RoomScheduleTab(state: state, bloc: bloc),
      ),
    );
  }

  void _openNotes() {
    showKeoBottomSheet<void>(
      context: context,
      title: 'Lưu ý cho nhau',
      child: BlocBuilder<RoomDetailBloc, RoomDetailState>(
        bloc: bloc,
        builder: (context, state) => RoomPlanTab(state: state, bloc: bloc, showNotes: true),
      ),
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
        body: SafeArea(
          child: BlocConsumer<RoomDetailBloc, RoomDetailState>(
            listenWhen: (previous, current) =>
                previous.room != current.room || previous.activeTab != current.activeTab,
            listener: (context, state) {
              if (state.room != null && !_tabs.contains(state.activeTab)) {
                final panel = state.activeTab;
                bloc.add(const RoomDetailTabChanged(tab: RoomDetailTab.plan));
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _openPanel(panel);
                  }
                });
              }
            },
            builder: (context, state) {
              if (state.isLoading && state.room == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final room = state.room;
              if (room == null) {
                return AppEmptyState(
                  icon: KeoIconType.info,
                  title: 'Không tải được thông tin kèo',
                  description: state.errorMessage,
                  action: AppButton(
                    label: 'Thử lại',
                    onPressed: () => bloc.add(const RoomDetailRefreshed()),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => bloc.add(const RoomDetailRefreshed()),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        Dimens.d20.responsive(),
                        Dimens.d8.responsive(),
                        Dimens.d20.responsive(),
                        0,
                      ),
                      sliver: SliverList.list(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: colors.secondaryTextColor,
                                    padding: EdgeInsets.zero,
                                    alignment: Alignment.centerLeft,
                                  ),
                                  onPressed: () => navigator.pop(),
                                  icon: KeoIcon(KeoIconType.back, size: Dimens.d18.responsive()),
                                  label: Text('Kèo của mình', style: AppTextStyles.tinyStrong()),
                                ),
                              ),
                              AppButton(
                                label: 'Thành viên - ${room.members.length}',
                                leadingIcon: KeoIconType.users,
                                variant: AppButtonVariant.outline,
                                size: AppButtonSize.small,
                                onPressed: () => _openPanel(RoomDetailTab.members),
                              ),
                              SizedBox(width: Dimens.d6.responsive()),
                              AppIconButton(
                                icon: KeoIconType.link,
                                tooltip: 'Mời bạn vào kèo',
                                size: Dimens.d44.responsive(),
                                onPressed: () => showInviteCodeSheet(context, room.inviteCode),
                              ),
                            ],
                          ),
                          SizedBox(height: Dimens.d8.responsive()),
                          RoomHeroHeader(room: room),
                          SizedBox(height: Dimens.d12.responsive()),
                          Row(
                            children: [
                              Expanded(
                                child: _quickAction(
                                  title: 'Hẹn giờ & đi cùng',
                                  subtitle: room.eventTime?.isNotEmpty == true
                                      ? room.eventTime!
                                      : 'Chọn giờ hẹn',
                                  icon: KeoIconType.clock,
                                  onTap: () => _openPanel(RoomDetailTab.schedule),
                                ),
                              ),
                              SizedBox(width: Dimens.d8.responsive()),
                              Expanded(
                                child: _quickAction(
                                  title: 'Lưu ý nhóm',
                                  subtitle: room.planNotes?.isNotEmpty == true
                                      ? room.planNotes!
                                      : 'Nhắc nhau ở đây',
                                  icon: KeoIconType.info,
                                  onTap: _openNotes,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: Dimens.d8.responsive()),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: colors.lineColor)),
                            ),
                            child: Row(
                              children: _tabs
                                  .map((tab) {
                                    final selected = tab == state.activeTab;
                                    final count = switch (tab) {
                                      RoomDetailTab.ideas => room.proposals.length,
                                      RoomDetailTab.money => state.expenses?.expenses.length ?? 0,
                                      RoomDetailTab.album => state.albumPhotos.length,
                                      _ => 0,
                                    };
                                    return Expanded(
                                      child: Semantics(
                                        selected: selected,
                                        child: InkWell(
                                          onTap: () => bloc.add(RoomDetailTabChanged(tab: tab)),
                                          child: Container(
                                            constraints: BoxConstraints(
                                              minHeight: Dimens.d48.responsive(),
                                            ),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: selected
                                                      ? colors.primaryColor
                                                      : Colors.transparent,
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              '${tab.label}${count > 0 ? ' $count' : ''}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.tinyStrong(
                                                color: selected
                                                    ? colors.primaryColor
                                                    : colors.secondaryTextColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                          ),
                          SizedBox(height: Dimens.d18.responsive()),
                        ],
                      ),
                    ),
                    if (state.activeTab == RoomDetailTab.album)
                      SliverFillRemaining(child: _buildActiveTab(state))
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          Dimens.d20.responsive(),
                          0,
                          Dimens.d20.responsive(),
                          Dimens.d32.responsive(),
                        ),
                        sliver: SliverToBoxAdapter(child: _buildActiveTab(state)),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _quickAction({
    required String title,
    required String subtitle,
    required KeoIconType icon,
    required VoidCallback onTap,
  }) {
    final colors = AppColors.of(context);
    return AppCard(
      onTap: onTap,
      borderRadius: Dimens.d14.responsive(),
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d12.responsive(),
        vertical: Dimens.d10.responsive(),
      ),
      child: Row(
        children: [
          KeoIcon(icon, size: Dimens.d18.responsive(), color: colors.primaryColor),
          SizedBox(width: Dimens.d8.responsive()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.tinyStrong(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.micro(color: colors.secondaryTextColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTab(RoomDetailState state) => switch (state.activeTab) {
    RoomDetailTab.ideas => RoomPlanTab(state: state, bloc: bloc, section: RoomPlanSubTab.ideas),
    RoomDetailTab.money => RoomMoneyTab(state: state, bloc: bloc),
    RoomDetailTab.album => RoomAlbumTab(key: ValueKey(state.roomId), state: state, bloc: bloc),
    _ => RoomPlanTab(state: state, bloc: bloc),
  };
}
