import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import 'bloc/timeline_bloc.dart';
import 'bloc/timeline_event.dart';
import 'bloc/timeline_state.dart';
import 'widgets/manage_moment_sheet.dart';
import 'widgets/memory_month_card.dart';

@RoutePage()
class TimelinePage extends StatefulWidget {
  const TimelinePage({super.key});

  @override
  State<TimelinePage> createState() => _TimelinePageState();
}

class _TimelinePageState extends BasePageState<TimelinePage, TimelineBloc> {
  @override
  void initState() {
    super.initState();
    bloc.add(const TimelineInitiated());
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return BlocListener<TimelineBloc, TimelineState>(
      listenWhen: (previous, current) =>
          previous.toastMessage != current.toastMessage && current.toastMessage.isNotEmpty,
      listener: (context, state) {
        KeoToast.show(context, state.toastMessage);
        bloc.add(const TimelineFeedbackCleared());
      },
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return CommonScaffold(
      appBar: const MainTabAppBar(title: 'Thời gian'),
      body: SafeArea(
        top: false,
        bottom: false,
        child: BlocBuilder<TimelineBloc, TimelineState>(
          buildWhen: (previous, current) =>
              previous.isLoading != current.isLoading ||
              previous.errorMessage != current.errorMessage ||
              previous.moments != current.moments ||
              previous.isGridView != current.isGridView ||
              previous.selectedMonthKey != current.selectedMonthKey,
          builder: (context, state) {
            if (state.isLoading && state.moments.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage.isNotEmpty && state.moments.isEmpty) {
              return SingleChildScrollView(
                padding: EdgeInsets.all(Dimens.d20.responsive()),
                child: AppEmptyState(
                  icon: KeoIconType.clock,
                  title: 'Chưa tải được kỷ niệm',
                  description: state.errorMessage,
                  action: AppButton(
                    label: 'Thử lại',
                    onPressed: () => bloc.add(const TimelineInitiated()),
                  ),
                ),
              );
            }

            final filtered = state.filteredMoments;
            final visibleMonths = state.visibleMonths;

            return RefreshIndicator(
              onRefresh: () async {
                bloc.add(const TimelineRefreshed());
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
                        child: Text(
                          '${state.moments.length} khoảnh khắc của bạn',
                          style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                        ),
                      ),
                      AppIconButton(
                        icon: state.isGridView ? KeoIconType.rooms : KeoIconType.grid,
                        tooltip: state.isGridView
                            ? 'Xem lịch kỷ niệm'
                            : 'Xem tất cả ảnh dạng lưới',
                        variant: AppIconButtonVariant.pale,
                        size: Dimens.d44.responsive(),
                        onPressed: () => bloc.add(const TimelineLayoutToggled()),
                      ),
                    ],
                  ),
                  SizedBox(height: Dimens.d12.responsive()),
                  AppFilterChips<String>(
                    items: [
                      const AppFilterChipItem<String>(value: '', label: 'Mọi tháng'),
                      for (final monthKey in state.availableMonths)
                        AppFilterChipItem<String>(
                          value: monthKey,
                          label: _formatMonthChip(monthKey),
                        ),
                    ],
                    selectedValue: state.selectedMonthKey,
                    onSelected: (monthKey) => bloc.add(
                      TimelineMonthFilterChanged(monthKey: monthKey),
                    ),
                  ),
                  SizedBox(height: Dimens.d16.responsive()),
                  if (state.isGridView)
                    if (filtered.isEmpty)
                      const AppEmptyState(
                        icon: KeoIconType.clock,
                        title: 'Chưa có khoảnh khắc nào',
                        description: 'Chụp một tấm hôm nay để lần sau còn nhìn lại.',
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: Dimens.d6.responsive(),
                          crossAxisSpacing: Dimens.d6.responsive(),
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final moment = filtered[index];

                          return PhotoTile(
                            imageUrl: moment.thumbnailUrl ?? moment.url,
                            dateLabel: _formatShortDate(moment.publishedAt),
                            onTap: () => showManageMomentSheet(
                              context: context,
                              bloc: bloc,
                              momentId: moment.momentId,
                            ),
                          );
                        },
                      )
                  else ...[
                    for (var i = 0; i < visibleMonths.length; i++) ...[
                      if (i > 0) SizedBox(height: Dimens.d16.responsive()),
                      MemoryMonthCard(
                        monthKey: visibleMonths[i],
                        moments: state.moments,
                        onDayTap: (date, dayMoments) {
                          if (dayMoments.length == 1) {
                            showManageMomentSheet(
                              context: context,
                              bloc: bloc,
                              momentId: dayMoments.first.momentId,
                            );
                          } else {
                            _openDayMomentsSheet(context, date, dayMoments);
                          }
                        },
                      ),
                    ],
                    if (filtered.isEmpty) ...[
                      SizedBox(height: Dimens.d16.responsive()),
                      Text(
                        'Chụp một tấm hôm nay để lần sau còn nhìn lại.',
                        style: AppTextStyles.sub(color: colors.secondaryTextColor),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                  SizedBox(height: Dimens.d20.responsive()),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      KeoIcon(
                        KeoIconType.lock,
                        size: Dimens.d14.responsive(),
                        color: colors.secondaryTextColor,
                      ),
                      SizedBox(width: Dimens.d6.responsive()),
                      Flexible(
                        child: Text(
                          'Góc riêng của bạn · lưu cả ảnh đã góp vào kèo',
                          style: AppTextStyles.tiny(color: colors.secondaryTextColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openDayMomentsSheet(
    BuildContext context,
    DateTime date,
    List<Moment> dayMoments,
  ) {
    final dayStr = date.day.toString().padLeft(2, '0');
    final monthStr = date.month.toString().padLeft(2, '0');

    showKeoBottomSheet<void>(
      context: context,
      title: 'Kỷ niệm ngày $dayStr/$monthStr',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: Dimens.d8.responsive(),
          crossAxisSpacing: Dimens.d8.responsive(),
        ),
        itemCount: dayMoments.length,
        itemBuilder: (sheetContext, index) {
          final moment = dayMoments[index];

          return PhotoTile(
            imageUrl: moment.thumbnailUrl ?? moment.url,
            onTap: () {
              Navigator.of(sheetContext).maybePop();
              showManageMomentSheet(
                context: context,
                bloc: bloc,
                momentId: moment.momentId,
              );
            },
          );
        },
      ),
    );
  }

  String _formatMonthChip(String monthKey) {
    final parts = monthKey.split('-');
    if (parts.length != 2) {
      return monthKey;
    }

    return 'Th${int.parse(parts[1])}/${parts[0]}';
  }

  String _formatShortDate(DateTime? dt) {
    if (dt == null) {
      return '';
    }
    final local = dt.toLocal();

    return '${local.day}/${local.month}';
  }
}
