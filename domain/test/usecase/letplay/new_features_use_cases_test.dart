import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockMembershipRepository extends Mock implements RoomMembershipRepository {}

class _MockCollaborationRepository extends Mock implements RoomCollaborationRepository {}

class _MockMomentRepository extends Mock implements MomentRepository {}

class _MockPhotoRepository extends Mock implements PhotoRepository {}

class _MockRepository extends Mock implements Repository {}

class _MockAppNavigator extends Mock implements AppNavigator {}

void main() {
  group('GetAggregatedNotificationsUseCase', () {
    test('merges notifications across rooms, sorts descending, tolerates room errors', () async {
      final membership = _MockMembershipRepository();
      final collaboration = _MockCollaborationRepository();

      when(() => membership.getMyRooms()).thenAnswer(
        (_) async => const [
          MyRoom(roomId: 'room-1', name: 'Đà Lạt'),
          MyRoom(roomId: 'room-2', name: 'Cà phê'),
        ],
      );

      final older = DateTime(2026, 11, 1, 10);
      final newer = DateTime(2026, 11, 2, 12);

      when(() => collaboration.getRoomCollaboration(roomId: 'room-1')).thenAnswer(
        (_) async => RoomCollaboration(
          notifications: [
            RoomNotification(
              id: 'n-1',
              title: 'Cũ',
              createdAt: older,
              read: true,
            ),
            RoomNotification(
              id: 'n-2',
              title: 'Mới',
              createdAt: newer,
              read: false,
            ),
          ],
        ),
      );
      when(() => collaboration.getRoomCollaboration(roomId: 'room-2')).thenThrow(
        Exception('network error'),
      );

      final output = await GetAggregatedNotificationsUseCase(membership, collaboration).execute(
        const GetAggregatedNotificationsInput(),
      );

      expect(output.notifications.length, 2);
      expect(output.notifications.first.id, 'n-2');
      expect(output.notifications.first.roomName, 'Đà Lạt');
      expect(output.notifications.last.id, 'n-1');
    });
  });

  group('GetMyMomentsUseCase', () {
    test('returns moments from repository', () async {
      final repo = _MockMomentRepository();
      const moment = Moment(momentId: 'm-1', caption: 'Hoàng hôn');
      when(() => repo.getMyMoments()).thenAnswer((_) async => const [moment]);

      final output = await GetMyMomentsUseCase(repo).execute(const GetMyMomentsInput());

      expect(output.moments, const [moment]);
    });
  });

  group('GetRoomAlbumUseCase', () {
    test('returns album from photo repository', () async {
      final repo = _MockPhotoRepository();
      const album = RoomAlbum(id: 'alb-1', roomId: 'room-1', visiblePhotoCount: 3);
      when(() => repo.getRoomAlbum(roomId: 'room-1')).thenAnswer((_) async => album);

      final output = await GetRoomAlbumUseCase(repo).execute(
        const GetRoomAlbumInput(roomId: 'room-1'),
      );

      expect(output.album, album);
    });
  });

  group('LogoutUseCase', () {
    test('clears user data and navigates to login when logged in', () async {
      final repo = _MockRepository();
      final navigator = _MockAppNavigator();

      when(() => repo.isLoggedIn).thenReturn(true);
      when(() => repo.logout()).thenAnswer((_) async {});
      when(() => navigator.replaceAll([const AppRouteInfo.login()])).thenAnswer((_) async {});

      await LogoutUseCase(repo, navigator).execute(const LogoutInput());

      verify(() => repo.logout()).called(1);
      verify(() => navigator.replaceAll([const AppRouteInfo.login()])).called(1);
    });

    test('no-ops when not logged in', () async {
      final repo = _MockRepository();
      final navigator = _MockAppNavigator();

      when(() => repo.isLoggedIn).thenReturn(false);

      await LogoutUseCase(repo, navigator).execute(const LogoutInput());

      verifyNever(() => repo.logout());
      verifyNever(() => navigator.replaceAll([const AppRouteInfo.login()]));
    });
  });
}
