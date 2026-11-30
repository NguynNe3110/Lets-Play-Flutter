import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'settings_event.freezed.dart';

abstract class SettingsEvent extends BaseBlocEvent {
  const SettingsEvent();
}

@freezed
abstract class SettingsInitiated extends SettingsEvent with _$SettingsInitiated {
  const SettingsInitiated._();

  const factory SettingsInitiated() = _SettingsInitiated;
}

@freezed
abstract class SettingsRefreshed extends SettingsEvent with _$SettingsRefreshed {
  const SettingsRefreshed._();

  const factory SettingsRefreshed() = _SettingsRefreshed;
}

@freezed
abstract class SettingsFriendRequestResponded extends SettingsEvent
    with _$SettingsFriendRequestResponded {
  const SettingsFriendRequestResponded._();

  const factory SettingsFriendRequestResponded({
    required String requestId,
    required bool accept,
  }) = _SettingsFriendRequestResponded;
}

@freezed
abstract class SettingsBlockToggled extends SettingsEvent with _$SettingsBlockToggled {
  const SettingsBlockToggled._();

  const factory SettingsBlockToggled({
    required String userId,
    required bool block,
  }) = _SettingsBlockToggled;
}

@freezed
abstract class SettingsLogoutRequested extends SettingsEvent with _$SettingsLogoutRequested {
  const SettingsLogoutRequested._();

  const factory SettingsLogoutRequested() = _SettingsLogoutRequested;
}

@freezed
abstract class SettingsFeedbackCleared extends SettingsEvent with _$SettingsFeedbackCleared {
  const SettingsFeedbackCleared._();

  const factory SettingsFeedbackCleared() = _SettingsFeedbackCleared;
}
