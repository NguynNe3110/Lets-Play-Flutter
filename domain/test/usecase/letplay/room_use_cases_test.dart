import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockMembershipRepository extends Mock implements RoomMembershipRepository {}
class MockIntegrationRepository extends Mock implements RoomIntegrationRepository {}

void main() {
  test('create room trims form text while preserving ids and local date/time', () async {
    final repository = MockMembershipRepository();
    const room = Room(id: 'room-1');
    when(() => repository.createRoom(
      requestId: 'request-1',
      guestId: 'guest-1',
      displayName: 'An',
      roomName: 'Weekend',
      eventDate: '2026-12-05',
      eventTime: '08:00:00',
      region: 'Da Lat',
    )).thenAnswer((_) async => room);

    final result = await CreateRoomUseCase(repository).execute(
      const CreateRoomInput(
        requestId: 'request-1',
        guestId: 'guest-1',
        displayName: ' An ',
        roomName: ' Weekend ',
        eventDate: '2026-12-05',
        eventTime: '08:00:00',
        region: ' Da Lat ',
      ),
    );

    expect(result.room, room);
  });

  test('void use case completes only after the repository operation finishes', () async {
    final repository = MockMembershipRepository();
    final gate = Completer<void>();
    when(() => repository.leaveRoom(roomId: 'room-1')).thenAnswer((_) => gate.future);
    var completed = false;

    final pending = LeaveRoomUseCase(repository)
        .execute(const LeaveRoomInput(roomId: 'room-1'))
        .then((output) {
      completed = true;
      return output;
    });
    await Future<void>.delayed(Duration.zero);
    expect(completed, isFalse);
    gate.complete();
    expect(await pending, isA<LeaveRoomOutput>());
  });

  test('known app exceptions retain their identity through execute', () async {
    final repository = MockMembershipRepository();
    const error = RemoteException(
      kind: RemoteExceptionKind.serverUndefined,
      httpErrorCode: 404,
    );
    when(() => repository.previewRoom(inviteCode: 'ABC123')).thenThrow(error);

    await expectLater(
      PreviewRoomUseCase(repository).execute(
        const PreviewRoomInput(inviteCode: 'ABC123'),
      ),
      throwsA(same(error)),
    );
  });

  test('unexpected repository errors follow the base exception contract', () async {
    final repository = MockMembershipRepository();
    when(() => repository.getRoom(roomId: 'room-1')).thenThrow(StateError('Unavailable'));

    await expectLater(
      GetRoomUseCase(repository).execute(const GetRoomInput(roomId: 'room-1')),
      throwsA(isA<AppUncaughtException>()),
    );
  });

  test('calendar output preserves the absence of a linked event', () async {
    final repository = MockIntegrationRepository();
    when(() => repository.getCalendarLink(roomId: 'room-1')).thenAnswer((_) async => null);

    final result = await GetCalendarLinkUseCase(repository).execute(
      const GetCalendarLinkInput(roomId: 'room-1'),
    );

    expect(result.calendarLink, isNull);
  });

  test('watch use case forwards revisions and cancellation to the repository', () async {
    final repository = MockMembershipRepository();
    final cancelled = Completer<void>();
    final controller = StreamController<RoomEvent>(
      onCancel: cancelled.complete,
    );
    when(() => repository.watchRoomEvents(
      roomId: 'room-1', lastKnownRevision: 8,
    )).thenAnswer((_) => controller.stream);

    final first = WatchRoomEventsUseCase(repository).execute(
      const WatchRoomEventsInput(roomId: 'room-1', lastKnownRevision: 8),
    ).first;
    controller.add(const RoomEvent.ready(RoomReadyEvent(
      roomId: 'room-1', revision: 9,
    )));

    expect((await first as RoomReady).data.revision, 9);
    await cancelled.future;
    await controller.close();
  });
}
