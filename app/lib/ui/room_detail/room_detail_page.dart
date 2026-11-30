import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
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
  const RoomDetailPage({
    required this.roomId,
    this.initialTab,
    super.key,
  });

  final String roomId;
  final String? initialTab;

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends BasePageState<RoomDetailPage, RoomDetailBloc> {
  @override
  void initState() {
    super.initState();
    bloc.add(
      RoomDetailInitiated(
        roomId: widget.roomId,
        initialTab: widget.initialTab,
      ),
    );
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
          listenWhen: (previous, current) => previous.shouldPop != current.shouldPop && current.shouldPop,
          listener: (context, state) {
            navigator.pop();
          },
        ),
      ],
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Kèo',
        leadingIcon: LeadingIcon.back,
      ),
      body: SafeArea(
        child: BlocBuilder<RoomDetailBloc, RoomDetailState>(
          buildWhen: (previous, current) =>
              previous.isLoading != current.isLoading ||
              previous.errorMessage != current.errorMessage ||
              previous.room != current.room ||
              previous.collaboration != current.collaboration ||
              previous.expenses != current.expenses ||
              previous.album != current.album ||
              previous.albumPhotos != current.albumPhotos ||
              previous.albumComments != current.albumComments ||
              previous.activePhotoComments != current.activePhotoComments ||
              previous.calendarLink != current.calendarLink ||
              previous.activeTab != current.activeTab ||
              previous.planSubTab != current.planSubTab ||
              previous.draftOrderIds != current.draftOrderIds ||
              previous.onlineMembershipIds != current.onlineMembershipIds ||
              previous.albumAuthorFilter != current.albumAuthorFilter ||
              previous.isSubmitting != current.isSubmitting,
          builder: (context, state) {
            if (state.isLoading && state.room == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage.isNotEmpty && state.room == null) {
              return SingleChildScrollView(
                padding: EdgeInsets.all(Dimens.d20.responsive()),
                child: AppEmptyState(
                  icon: KeoIconType.info,
                  title: 'Không tải được thông tin kèo',
                  description: state.errorMessage,
                  action: AppButton(
                    label: 'Thử lại',
                    onPressed: () => bloc.add(const RoomDetailRefreshed()),
                  ),
                ),
              );
            }

            final room = state.room;
            if (room == null) {
              return const SizedBox.shrink();
            }

            return RefreshIndicator(
              onRefresh: () async {
                bloc.add(const RoomDetailRefreshed());
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  Dimens.d20.responsive(),
                  Dimens.d12.responsive(),
                  Dimens.d20.responsive(),
                  Dimens.d32.responsive(),
                ),
                children: [
                  RoomHeroHeader(room: room),
                  SizedBox(height: Dimens.d14.responsive()),
                  AppFilterChips<RoomDetailTab>(
                    items: RoomDetailTab.values
                        .map(
                          (tab) => AppFilterChipItem<RoomDetailTab>(
                            value: tab,
                            label: tab.label,
                            icon: tab.icon,
                          ),
                        )
                        .toList(growable: false),
                    selectedValue: state.activeTab,
                    onSelected: (tab) => bloc.add(RoomDetailTabChanged(tab: tab)),
                  ),
                  SizedBox(height: Dimens.d18.responsive()),
                  _buildActiveTab(state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActiveTab(RoomDetailState state) {
    switch (state.activeTab) {
      case RoomDetailTab.plan:
        return RoomPlanTab(state: state, bloc: bloc);
      case RoomDetailTab.schedule:
        return RoomScheduleTab(state: state, bloc: bloc);
      case RoomDetailTab.money:
        return RoomMoneyTab(state: state, bloc: bloc);
      case RoomDetailTab.album:
        return RoomAlbumTab(state: state, bloc: bloc);
      case RoomDetailTab.members:
        return RoomMembersTab(state: state, bloc: bloc);
    }
  }
}
