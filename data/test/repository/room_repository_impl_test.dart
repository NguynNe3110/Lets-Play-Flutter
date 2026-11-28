import 'dart:async';
import 'dart:convert';

import 'package:data/data.dart';
import 'package:data/src/repository/room_repository_context.dart';
import 'package:dio/dio.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import 'room_test_support.dart';

void main() {
  registerFallbackValue(RequestOptions(path: '/'));

  late RoomApiClient client;
  late MockRoomHttpAdapter adapter;
  late MockRoomPreferences preferences;
  late MockRoomTokenStore tokens;
  late RoomMembershipRepository membership;
  late RoomProposalRepository proposals;
  late RoomCollaborationRepository collaboration;
  late RoomExpenseRepository expenses;
  late RoomIntegrationRepository integrations;
  late RoomTestMappers mappers;
  late List<RequestOptions> requests;
  late Map<String, String> savedTokens;
  late String accountToken;
  late FutureOr<ResponseBody> Function(RequestOptions) respond;
  late Completer<void> saveStarted;
  Completer<void>? saveBarrier;

  ResponseBody jsonResponse(Object? json, {int status = 200}) =>
      ResponseBody.fromString(
        jsonEncode(json), status,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );

  setUp(() {
    client = RoomApiClient();
    adapter = MockRoomHttpAdapter();
    client.dio.httpClientAdapter = adapter;
    preferences = MockRoomPreferences();
    tokens = MockRoomTokenStore();
    requests = [];
    savedTokens = {};
    accountToken = 'account-session';
    saveStarted = Completer<void>();
    saveBarrier = null;

    when(() => preferences.accessToken).thenAnswer((_) async => accountToken);
    when(() => tokens.read(any())).thenAnswer(
      (call) async => savedTokens[call.positionalArguments.first as String],
    );
    when(() => tokens.readAll()).thenAnswer((_) async => Map.of(savedTokens));
    when(() => tokens.save(any(), any())).thenAnswer((call) async {
      if (!saveStarted.isCompleted) {
        saveStarted.complete();
      }
      final barrier = saveBarrier;
      if (barrier != null) {
        await barrier.future;
      }
      savedTokens[call.positionalArguments[0] as String] =
          call.positionalArguments[1] as String;
    });
    respond = (_) => jsonResponse({'id': 'room-1'});
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((call) async {
      final request = call.positionalArguments[0] as RequestOptions;
      requests.add(request);
      return respond(request);
    });

    mappers = RoomTestMappers();
    final service = RoomApiService(client, RoomSseClient(client));
    final context = RoomRepositoryContext(service, preferences, tokens, mappers.room);
    membership = RoomMembershipRepositoryImpl(
      context, mappers.accountRoom, mappers.roomPreview, mappers.myRoom, mappers.events,
    );
    proposals = RoomProposalRepositoryImpl(context);
    collaboration = RoomCollaborationRepositoryImpl(context, mappers.roomCollaboration);
    expenses = RoomExpenseRepositoryImpl(
      context, mappers.roomExpenses, mappers.myExpenses, mappers.expense,
    );
    integrations = RoomIntegrationRepositoryImpl(context, mappers.calendarLink);
  });

  tearDown(() => client.dio.close(force: true));

  test('maps nested room data, instants, local times and unknown enums', () {
    final room = mappers.room.mapToEntity(ApiRoomData.fromJson({
      'id': 'room-1',
      'phase': 'A_FUTURE_PHASE',
      'createdAt': '2026-11-26T11:15:30Z',
      'eventDate': '2026-12-05',
      'eventTime': '08:00:00',
      'members': [
        {'id': 'member-1', 'role': 'HOST', 'online': true},
      ],
      'proposals': [
        {
          'id': 'proposal-1',
          'myVoteValue': 0,
          'scheduledTime': '2026-12-05T19:00:00',
          'comments': [
            {'content': 'Meet at 7', 'writtenByMe': true},
          ],
        },
        {'id': 'proposal-2'},
      ],
      'availabilitySlots': [
        {'id': 'slot-1', 'availableByMe': true},
      ],
    }));

    expect(room.phase, RoomPhase.unknown);
    expect(room.createdAt, DateTime.utc(2026, 11, 26, 11, 15, 30));
    expect(room.eventDate, '2026-12-05');
    expect(room.eventTime, '08:00:00');
    expect(room.member, isNull);
    expect(room.members.single.role, RoomRole.host);
    expect(room.proposals.first.myVoteValue, 0);
    expect(room.proposals.last.myVoteValue, isNull);
    expect(room.proposals.first.scheduledTime, '2026-12-05T19:00:00');
    expect(room.proposals.first.comments.single.writtenByMe, isTrue);
    expect(room.availabilitySlots.single.availableByMe, isTrue);
  });

  test('maps signed integer balances and nullable personal balance', () {
    final expenses = mappers.roomExpenses.mapToEntity(
      ApiRoomExpensesData.fromJson({
        'balances': {
          'members': [
            {'membershipId': 'member-1', 'netAmount': -300000},
          ],
          'settlements': [
            {'status': 'FUTURE_STATUS', 'amount': 150000},
          ],
        },
      }),
    );
    expect(expenses.balances.members.single.netAmount, -300000);
    expect(expenses.balances.settlements.single.status, SettlementStatus.unknown);
    expect(mappers.myExpenses.mapToEntity(null).myBalance, isNull);
  });

  test('guest create waits for secure persistence and hides the token', () async {
    accountToken = '';
    saveBarrier = Completer<void>();
    respond = (_) => jsonResponse({
      'id': 'room-1', 'accessToken': 'guest-secret',
    }, status: 201);
    var completed = false;
    final pending = membership.createRoom(
      requestId: 'request-1', guestId: 'guest-1',
      displayName: 'An', roomName: 'Weekend',
    ).then((room) {
      completed = true;
      return room;
    });

    await saveStarted.future;
    expect(completed, isFalse);
    saveBarrier!.complete();
    final room = await pending;
    expect(savedTokens['room-1'], 'guest-secret');
    expect(room.accessToken, isNull);
    expect(room.toString(), isNot(contains('guest-secret')));
    expect(requests.single.headers['Authorization'], isNull);
    expect((requests.single.data as Map<String, dynamic>)['requestId'], 'request-1');
  });

  test('secure-storage failure is propagated instead of reporting success', () async {
    accountToken = '';
    respond = (_) => jsonResponse({'id': 'room-1', 'accessToken': 'guest-secret'});
    when(() => tokens.save(any(), any())).thenThrow(StateError('Storage unavailable'));

    await expectLater(
      membership.createRoom(
        requestId: 'request-1', guestId: 'guest-1',
        displayName: 'An', roomName: 'Weekend',
      ),
      throwsStateError,
    );
  });

  test('account creation uses account auth and needs no guest token', () async {
    final room = await membership.createRoom(
      requestId: 'request-1', guestId: 'guest-1',
      displayName: 'An', roomName: 'Weekend',
    );
    expect(room.id, 'room-1');
    expect(requests.single.headers['Authorization'], 'Bearer account-session');
    verifyNever(() => tokens.save(any(), any()));
  });

  test('guest join cannot succeed without a returned or persisted token', () async {
    accountToken = '';
    await expectLater(
      membership.joinRoom(
        guestId: 'guest-1', displayName: 'An', inviteCode: 'ABC123',
      ),
      throwsA(isA<RemoteException>().having(
        (error) => error.kind, 'kind', RemoteExceptionKind.decodeError,
      )),
    );
  });

  test('room operations prefer the saved guest membership over another account', () async {
    savedTokens['room-1'] = 'guest-secret';
    await membership.getRoom(roomId: 'room-1');
    expect(requests.single.headers['Authorization'], 'Bearer guest-secret');
  });

  test('mine combines account and all distinct guest tokens', () async {
    savedTokens.addAll({'room-1': 'guest-a', 'room-2': 'guest-b'});
    respond = (_) => jsonResponse([
      {'roomId': 'room-1', 'viewerRole': 'HOST'},
    ]);

    final rooms = await membership.getMyRooms();
    expect(rooms.single.viewerRole, RoomRole.host);
    expect(requests.single.headers['Authorization'], 'Bearer account-session');
    expect(requests.single.headers['X-Guest-Tokens'], 'guest-a,guest-b');
  });

  test('mine without any credentials returns an empty list without HTTP', () async {
    accountToken = '';
    expect(await membership.getMyRooms(), isEmpty);
    expect(requests, isEmpty);
  });

  test('claim sends both account and guest credentials', () async {
    savedTokens['room-1'] = 'guest-secret';
    respond = (_) => ResponseBody.fromString('', 200);

    await membership.claimRoom(roomId: 'room-1');
    expect(requests.single.headers['Authorization'], 'Bearer account-session');
    expect(requests.single.headers['X-Guest-Token'], 'guest-secret');
  });

  test('missing claim credentials fail before HTTP', () async {
    await expectLater(
      membership.claimRoom(roomId: 'room-1'),
      throwsA(isA<RemoteException>().having(
        (error) => error.httpErrorCode, 'status', 401,
      )),
    );
    expect(requests, isEmpty);
  });

  test('completion sends false but omits an unspecified skipped key', () async {
    await proposals.updateProposalCompletion(
      roomId: 'room-1', proposalId: 'proposal-1', completed: false,
    );
    expect(requests.single.method, 'PUT');
    expect(requests.single.data, {'completed': false});
  });

  test('expense requests serialize only allocation ids and integer amounts', () async {
    respond = (_) => jsonResponse({'id': 'expense-1', 'totalAmount': 100000});
    final expense = await expenses.createExpense(
      roomId: 'room-1', title: 'Dinner', totalAmount: 100000,
      payers: const [
        ExpenseAllocation(membershipId: 'member-1', displayName: 'An', amount: 100000),
      ],
      shares: const [
        ExpenseAllocation(membershipId: 'member-2', displayName: 'Binh', amount: 100000),
      ],
    );
    final body = requests.single.data as Map<String, dynamic>;
    expect(body['payers'], [{'membershipId': 'member-1', 'amount': 100000}]);
    expect(body['shares'], [{'membershipId': 'member-2', 'amount': 100000}]);
    expect(expense.totalAmount, 100000);
  });

  test('legacy IDEAS is normalized to the supported submit phase', () async {
    await proposals.changeRoomPhase(roomId: 'room-1', phase: RoomPhase.ideas);
    expect(requests.single.data, {'phase': 'COLLECTING'});
  });

  test('read-only attendance states cannot be submitted', () async {
    await expectLater(
      collaboration.updateAttendance(roomId: 'room-1', status: AttendanceStatus.noResponse),
      throwsArgumentError,
    );
    expect(requests, isEmpty);
  });

  test('a null calendar link stays null', () async {
    respond = (_) => jsonResponse(null);
    expect(await integrations.getCalendarLink(roomId: 'room-1'), isNull);
  });

  test('204 operations succeed and preserve guest access for historical expenses', () async {
    savedTokens['room-1'] = 'guest-secret';
    respond = (_) => ResponseBody.fromString('', 204);
    await membership.leaveRoom(roomId: 'room-1');
    expect(savedTokens['room-1'], 'guest-secret');
  });

  test('preview uses no auth and rejects missing identity', () async {
    respond = (_) => jsonResponse({});
    await expectLater(
      membership.previewRoom(inviteCode: 'ABC123'),
      throwsA(isA<RemoteException>().having(
        (error) => error.kind, 'kind', RemoteExceptionKind.decodeError,
      )),
    );
    expect(requests.single.headers['Authorization'], isNull);
  });

  test('malformed JSON shape is a decode error', () async {
    respond = (_) => jsonResponse([]);
    await expectLater(
      membership.previewRoom(inviteCode: 'ABC123'),
      throwsA(isA<RemoteException>().having(
        (error) => error.kind, 'kind', RemoteExceptionKind.decodeError,
      )),
    );
  });

  test('invalid JSON text is a decode error without exposing its body', () async {
    respond = (_) => ResponseBody.fromString(
      '{"accessToken":"do-not-log",broken',
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
    try {
      await membership.previewRoom(inviteCode: 'ABC123');
      fail('Expected a decoding failure');
    } on RemoteException catch (error) {
      expect(error.kind, RemoteExceptionKind.decodeError);
      expect(error.toString(), isNot(contains('do-not-log')));
    }
  });

  test('backend error code and Vietnamese message survive HTTP mapping', () async {
    respond = (_) => jsonResponse({
      'code': '403 FORBIDDEN', 'message': 'Bạn không có quyền thao tác.',
    }, status: 403);
    await expectLater(
      membership.getRoom(roomId: 'room-1'),
      throwsA(isA<RemoteException>()
          .having((error) => error.httpErrorCode, 'status', 403)
          .having((error) => error.generalServerErrorId, 'code', '403 FORBIDDEN')
          .having((error) => error.generalServerMessage, 'message', 'Bạn không có quyền thao tác.')),
    );
  });
}
