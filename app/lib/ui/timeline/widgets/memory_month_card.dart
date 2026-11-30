import 'package:cached_network_image/cached_network_image.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';

class MemoryMonthCard extends StatelessWidget {
  const MemoryMonthCard({
    required this.monthKey,
    required this.moments,
    required this.onDayTap,
    super.key,
  });

  final String monthKey;
  final List<Moment> moments;
  final void Function(DateTime date, List<Moment> dayMoments) onDayTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final parts = monthKey.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingEmpty = (firstDay.weekday + 6) % 7;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final byDay = <int, List<Moment>>{};
    for (final moment in moments) {
      final dt = moment.publishedAt?.toLocal();
      if (dt != null && dt.year == year && dt.month == month) {
        byDay.putIfAbsent(dt.day, () => <Moment>[]).add(moment);
      }
    }

    const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    final totalCells = leadingEmpty + daysInMonth;

    return AppCard(
      borderRadius: Dimens.d28.responsive(),
      padding: EdgeInsets.fromLTRB(
        Dimens.d16.responsive(),
        Dimens.d18.responsive(),
        Dimens.d16.responsive(),
        Dimens.d16.responsive(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tháng $month · $year',
                  style: AppTextStyles.h2(color: colors.primaryTextColor),
                ),
              ),
              Text(
                '${moments.length} ảnh',
                style: AppTextStyles.tiny(color: colors.secondaryTextColor),
              ),
            ],
          ),
          SizedBox(height: Dimens.d12.responsive()),
          Row(
            children: [
              for (final dayLabel in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      dayLabel,
                      style: AppTextStyles.micro(color: colors.secondaryTextColor),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: Dimens.d8.responsive()),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: Dimens.d5.responsive(),
              crossAxisSpacing: Dimens.d5.responsive(),
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              if (index < leadingEmpty) {
                return const SizedBox.shrink();
              }
              final day = index - leadingEmpty + 1;
              final cellDate = DateTime(year, month, day);
              final dayMoments = byDay[day] ?? const <Moment>[];
              final isToday = cellDate == today;
              final isFuture = cellDate.isAfter(today);

              return _MemoryDayCell(
                day: day,
                moments: dayMoments,
                isToday: isToday,
                isFuture: isFuture,
                onTap: dayMoments.isEmpty
                    ? null
                    : () => onDayTap(cellDate, dayMoments),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MemoryDayCell extends StatelessWidget {
  const _MemoryDayCell({
    required this.day,
    required this.moments,
    required this.isToday,
    required this.isFuture,
    this.onTap,
  });

  final int day;
  final List<Moment> moments;
  final bool isToday;
  final bool isFuture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = BorderRadius.circular(Dimens.d11.responsive());

    if (moments.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: isFuture ? colors.cameraStageColor : colors.paleGreenColor,
          borderRadius: radius,
          border: isToday ? Border.all(color: colors.primaryColor, width: 2) : null,
        ),
        child: Center(
          child: Text(
            '$day',
            style: AppTextStyles.tiny(
              color: isFuture ? colors.tertiaryTextColor : colors.secondaryTextColor,
            ),
          ),
        ),
      );
    }

    final first = moments.first;
    final imageUrl =
        (first.thumbnailUrl != null && first.thumbnailUrl!.isNotEmpty)
            ? first.thumbnailUrl!
            : first.url;

    return ClipRRect(
      borderRadius: radius,
      child: Material(
        color: colors.cameraStageColor,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: isToday ? Border.all(color: colors.primaryColor, width: 2) : null,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://'))
                  CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    errorWidget: (context, _, _) => ColoredBox(
                      color: colors.paleGreenColor,
                    ),
                  )
                else
                  ColoredBox(color: colors.paleGreenColor),
                Positioned(
                  left: Dimens.d4.responsive(),
                  bottom: Dimens.d4.responsive(),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimens.d4.responsive(),
                      vertical: Dimens.d1.responsive(),
                    ),
                    decoration: BoxDecoration(
                      color: colors.photoOverlayColor,
                      borderRadius: BorderRadius.circular(Dimens.d5.responsive()),
                    ),
                    child: Text(
                      '$day',
                      style: AppTextStyles.micro(color: colors.onPrimaryColor),
                    ),
                  ),
                ),
                if (moments.length > 1)
                  Positioned(
                    right: Dimens.d4.responsive(),
                    top: Dimens.d4.responsive(),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimens.d5.responsive(),
                        vertical: Dimens.d1.responsive(),
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryColor,
                        borderRadius: BorderRadius.circular(Dimens.d8.responsive()),
                      ),
                      child: Text(
                        '${moments.length}',
                        style: AppTextStyles.micro(color: colors.onPrimaryColor),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
