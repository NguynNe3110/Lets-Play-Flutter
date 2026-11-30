import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../app.dart';

@LazySingleton(as: BaseRouteInfoMapper)
class AppRouteInfoMapper extends BaseRouteInfoMapper {
  @override
  PageRouteInfo map(AppRouteInfo appRouteInfo) {
    return appRouteInfo.when(
      login: () => const LoginRoute(),
      main: () => const MainRoute(),
      itemDetail: (user) => ItemDetailRoute(user: user),
      chat: (
        conversationId,
        peerUserId,
        peerDisplayName,
        peerAvatarUrl,
        referencePlacement,
      ) =>
          ChatRoute(
        conversationId: conversationId,
        peerUserId: peerUserId,
        peerDisplayName: peerDisplayName,
        peerAvatarUrl: peerAvatarUrl,
        referencePlacement: referencePlacement,
      ),
      roomPreview: (initialInviteCode) =>
          RoomPreviewRoute(initialInviteCode: initialInviteCode),
      roomDetail: (roomId, initialTab) =>
          RoomDetailRoute(roomId: roomId, initialTab: initialTab),
      notifications: () => const NotificationsRoute(),
      settings: () => const SettingsRoute(),
    );
  }
}
