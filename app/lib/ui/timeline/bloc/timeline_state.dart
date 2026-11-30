import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'timeline_state.freezed.dart';

@freezed
abstract class TimelineState extends BaseBlocState with _$TimelineState {
  const TimelineState._();

  const factory TimelineState({
    @Default(<Moment>[]) List<Moment> moments,
    @Default(<AccountRoom>[]) List<AccountRoom> availableRooms,
    @Default(false) bool isGridView,
    @Default('') String selectedMonthKey,
    @Default(true) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default('') String errorMessage,
    @Default('') String toastMessage,
  }) = _TimelineState;

  static String monthKeyFor(DateTime dt) {
    final local = dt.toLocal();

    return '${local.year}-${local.month.toString().padLeft(2, '0')}';
  }

  List<String> get availableMonths {
    final nowKey = monthKeyFor(DateTime.now());
    final set = <String>{
      nowKey,
      for (final m in moments)
        if (m.publishedAt != null) monthKeyFor(m.publishedAt!),
    };
    final sorted = set.toList()..sort((a, b) => b.compareTo(a));

    return sorted;
  }

  List<String> get visibleMonths {
    if (selectedMonthKey.isEmpty) {
      return availableMonths;
    }

    return availableMonths.where((m) => m == selectedMonthKey).toList(growable: false);
  }

  List<Moment> get filteredMoments {
    if (selectedMonthKey.isEmpty) {
      return moments;
    }

    return moments
        .where(
          (m) => m.publishedAt != null && monthKeyFor(m.publishedAt!) == selectedMonthKey,
        )
        .toList(growable: false);
  }
}
