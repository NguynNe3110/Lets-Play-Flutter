import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'main_event.freezed.dart';

abstract class MainEvent extends BaseBlocEvent {
  const MainEvent();
}

@freezed
abstract class MainPageInitiated extends MainEvent with _$MainPageInitiated {
  const MainPageInitiated._();

  const factory MainPageInitiated({
    required int id,
  }) = _MainPageInitiated;
}

@freezed
abstract class MainUnreadRefreshRequested extends MainEvent with _$MainUnreadRefreshRequested {
  const MainUnreadRefreshRequested._();

  const factory MainUnreadRefreshRequested() = _MainUnreadRefreshRequested;
}

@freezed
abstract class MainBottomNavVisibilityChanged extends MainEvent
    with _$MainBottomNavVisibilityChanged {
  const MainBottomNavVisibilityChanged._();

  const factory MainBottomNavVisibilityChanged({
    required bool isVisible,
  }) = _MainBottomNavVisibilityChanged;
}
