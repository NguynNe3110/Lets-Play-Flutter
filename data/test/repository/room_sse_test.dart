import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:data/data.dart';
import 'package:dio/dio.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import 'room_test_support.dart';

void main() {
  registerFallbackValue(RequestOptions(path: '/'));

  test('SSE parser handles comments, BOM, multiline data and empty ids', () {
    final parser = RoomSseParser();
    expect(parser.addLine('\uFEFF: keep-alive'), isNull);
    parser.addLine('id: 12');
    parser.addLine('event: room.updated');
    parser.addLine('data: {"roomId":"room-1",');
    parser.addLine('data: "revision":12}');
    final message = parser.addLine('')!;
    expect(message.id, '12');
    expect(message.type, 'room.updated');
    expect(jsonDecode(message.data), {'roomId': 'room-1', 'revision': 12});

    parser.addLine('id:');
    parser.addLine('retry: 1500');
    parser.addLine('data: next');
    final next = parser.addLine('')!;
    expect(next.id, '');
    expect(next.type, 'message');
    expect(parser.retryMilliseconds, 1500);
  });

  test('all four envelopes map to their corresponding typed events', () {
    final mapper = RoomTestMappers().events;
    final ready = mapper.mapToEntity(const ApiRoomEventEnvelope(
      type: 'ready', payload: {'roomId': 'room-1', 'revision': 1},
    ));
    final updated = mapper.mapToEntity(const ApiRoomEventEnvelope(
      type: 'room.updated',
      payload: {'roomId': 'room-1', 'revision': 2, 'changedAt': '2026-11-26T12:00:00Z'},
    ));
    final presence = mapper.mapToEntity(const ApiRoomEventEnvelope(
      type: 'room.presence',
      payload: {'roomId': 'room-1', 'online': true, 'onlineMembershipIds': ['member-1']},
    ));
    final proposal = mapper.mapToEntity(const ApiRoomEventEnvelope(
      type: 'room.proposal-created',
      payload: {'roomId': 'room-1', 'proposalId': 'proposal-1', 'title': 'Đi ăn'},
    ));

    expect(ready, isA<RoomReady>());
    expect((updated as RoomUpdated).data.changedAt, DateTime.utc(2026, 11, 26, 12));
    expect((presence as RoomPresence).data.onlineMembershipIds, ['member-1']);
    expect((proposal as RoomProposalCreated).data.title, 'Đi ăn');
  });

  test('transport decodes split UTF-8/CRLF and cancellation releases the body', () async {
    final client = RoomApiClient();
    final adapter = MockRoomHttpAdapter();
    client.dio.httpClientAdapter = adapter;
    final body = StreamController<Uint8List>();
    final connected = Completer<void>();

    when(() => adapter.fetch(any(), any(), any())).thenAnswer((call) async {
      final request = call.positionalArguments.first as RequestOptions;
      expect(request.headers['Authorization'], 'Bearer guest-test-token');
      expect(request.headers['Last-Event-ID'], '7');
      connected.complete();
      return ResponseBody(body.stream, 200, headers: {
        Headers.contentTypeHeader: ['text/event-stream; charset=utf-8'],
      });
    });
    final service = RoomApiService(client, RoomSseClient(client));
    final received = service.watchRoomEvents(
      roomId: 'room-1', accessToken: 'guest-test-token', lastKnownRevision: 7,
    ).first;
    await connected.future;
    final bytes = utf8.encode(
      ': keep-alive\r\nid: 8\r\nevent: room.proposal-created\r\n'
      'data: {"roomId":"room-1","title":"Đi ăn"}\r\n\r\n',
    );
    // Every byte is a separate chunk, including multibyte Vietnamese characters.
    for (final byte in bytes) {
      body.add(Uint8List.fromList([byte]));
    }
    final event = await received;
    expect(event.payload['title'], 'Đi ăn');
    await Future<void>.delayed(Duration.zero);
    expect(body.hasListener, isFalse);
    await body.close();
    client.dio.close(force: true);
  });

  test('reconnect resumes from the latest complete event id', () async {
    final client = RoomApiClient();
    final adapter = MockRoomHttpAdapter();
    client.dio.httpClientAdapter = adapter;
    var connections = 0;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((call) async {
      final request = call.positionalArguments.first as RequestOptions;
      connections++;
      final text = connections == 1
          ? 'retry: 1\nid: 10\nevent: ready\ndata: {"roomId":"room-1","revision":10}\n\n'
          : 'id: 11\nevent: room.updated\ndata: {"roomId":"room-1","revision":11}\n\n';
      if (connections == 2) {
        expect(request.headers['Last-Event-ID'], '10');
      }
      return ResponseBody.fromString(text, 200, headers: {
        Headers.contentTypeHeader: ['text/event-stream'],
      });
    });
    final messages = await RoomSseClient(client).watch(
      path: '/api/rooms/room-1/events', accessToken: 'guest-test-token',
    ).take(2).toList();

    expect(messages.map((event) => event.id), ['10', '11']);
    expect(connections, 2);
    client.dio.close(force: true);
  });

  test('401 closes the SSE stream rather than retrying indefinitely', () async {
    final client = RoomApiClient();
    final adapter = MockRoomHttpAdapter();
    client.dio.httpClientAdapter = adapter;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async =>
        ResponseBody.fromString('{"code":"401 UNAUTHORIZED"}', 401, headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        }));

    await expectLater(
      RoomSseClient(client).watch(
        path: '/api/rooms/room-1/events', accessToken: 'expired-test-token',
      ).toList(),
      throwsA(isA<RemoteException>().having(
        (error) => error.httpErrorCode, 'status', 401,
      )),
    );
    verify(() => adapter.fetch(any(), any(), any())).called(1);
    client.dio.close(force: true);
  });
}
