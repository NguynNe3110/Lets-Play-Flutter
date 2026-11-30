import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain.dart';

part 'app_route_info.freezed.dart';

/// page
@freezed
abstract class AppRouteInfo with _$AppRouteInfo {
  const factory AppRouteInfo.login() = _Login;
  const factory AppRouteInfo.main() = _Main;
  const factory AppRouteInfo.itemDetail(User user) = _UserDetail;
  const factory AppRouteInfo.chat({
    String? conversationId,
    String? peerUserId,
    @Default('') String peerDisplayName,
    String? peerAvatarUrl,
    PhotoPlacement? referencePlacement,
  }) = _Chat;
  const factory AppRouteInfo.roomPreview({String? initialInviteCode}) = _RoomPreview;
  const factory AppRouteInfo.roomDetail({
    required String roomId,
    String? initialTab,
  }) = _RoomDetail;
  const factory AppRouteInfo.notifications() = _Notifications;
  const factory AppRouteInfo.settings() = _Settings;
}
