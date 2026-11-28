import 'package:freezed_annotation/freezed_annotation.dart';

part 'public_config.freezed.dart';

@freezed
abstract class PublicConfig with _$PublicConfig {
  const factory PublicConfig({
    @Default(PublicConfig.defaultVapidPublicKey) String? vapidPublicKey,
    @Default(PublicConfig.defaultGoogleClientId) String? googleClientId,
  }) = _PublicConfig;

  static const String? defaultVapidPublicKey = null;
  static const String? defaultGoogleClientId = null;
}

@freezed
abstract class SystemHealth with _$SystemHealth {
  const factory SystemHealth({
    @Default(SystemHealth.defaultStatus) String status,
    @Default(SystemHealth.defaultDatabase) bool database,
  }) = _SystemHealth;

  static const defaultStatus = '';
  static const defaultDatabase = false;
}

@freezed
abstract class CronPing with _$CronPing {
  const factory CronPing({
    @Default(CronPing.defaultStatus) String status,
    @Default(CronPing.defaultSource) String source,
    @Default(CronPing.defaultLastPingAt) DateTime? lastPingAt,
    @Default(CronPing.defaultPingCount) int pingCount,
  }) = _CronPing;

  static const defaultStatus = '';
  static const defaultSource = '';
  static const DateTime? defaultLastPingAt = null;
  static const defaultPingCount = 0;
}
