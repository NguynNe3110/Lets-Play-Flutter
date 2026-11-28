import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'room_api_client.dart';

class RoomSseMessage {
  const RoomSseMessage({
    required this.type,
    required this.data,
    this.id,
  });

  final String type;
  final String data;
  final String? id;
}

/// Stateful SSE line parser; UTF-8 and CRLF boundaries are handled upstream.
class RoomSseParser {
  RoomSseParser({String? lastEventId}) : _lastEventId = lastEventId;

  String _type = 'message';
  String? _lastEventId;
  final List<String> _data = [];
  bool _firstLine = true;
  int? retryMilliseconds;

  RoomSseMessage? addLine(String line) {
    if (_firstLine) {
      _firstLine = false;
      if (line.startsWith('\uFEFF')) {
        line = line.substring(1);
      }
    }
    if (line.isEmpty) {
      final message = _data.isEmpty
          ? null
          : RoomSseMessage(
              type: _type,
              data: _data.join('\n'),
              id: _lastEventId,
            );
      _type = 'message';
      _data.clear();
      return message;
    }
    if (line.startsWith(':')) {
      return null;
    }
    final separator = line.indexOf(':');
    final field = separator < 0 ? line : line.substring(0, separator);
    var value = separator < 0 ? '' : line.substring(separator + 1);
    if (value.startsWith(' ')) {
      value = value.substring(1);
    }
    switch (field) {
      case 'event':
        _type = value.isEmpty ? 'message' : value;
      case 'data':
        _data.add(value);
      case 'id':
        if (!value.contains('\u0000')) {
          _lastEventId = value;
        }
      case 'retry':
        if (RegExp(r'^\d+$').hasMatch(value)) {
          retryMilliseconds = int.tryParse(value);
        }
    }
    return null;
  }
}

@LazySingleton()
class RoomSseClient {
  const RoomSseClient(this._client);

  final RoomApiClient _client;

  /// Each subscription owns its connection and reconnect timer.
  /// Auth/other terminal 4xx errors close the stream; transient failures retry.
  Stream<RoomSseMessage> watch({
    required String path,
    required String accessToken,
    int? lastKnownRevision,
  }) {
    late final StreamController<RoomSseMessage> controller;
    StreamSubscription<String>? subscription;
    CancelToken? cancellation;
    Timer? reconnectTimer;
    var stopped = false;
    String? lastEventId = lastKnownRevision?.toString();
    var reconnectDelay = const Duration(seconds: 3);

    late Future<void> Function() connect;

    void scheduleReconnect() {
      if (stopped || controller.isClosed) {
        return;
      }
      reconnectTimer?.cancel();
      reconnectTimer = Timer(reconnectDelay, () => unawaited(connect()));
    }

    void fail(Object error, StackTrace stackTrace) {
      if (stopped || controller.isClosed) {
        return;
      }
      if (error is DioException && error.response?.data is ResponseBody) {
        final body = error.response!.data as ResponseBody;
        unawaited(body.stream.drain<void>().catchError((Object _) {}));
      }
      final mapped = _client.mapError(error);
      controller.addError(mapped, stackTrace);
      final status = mapped.httpErrorCode;
      final terminalHttpError =
          status != null && status >= 400 && status < 500 && status != 408 && status != 429;
      if (terminalHttpError || mapped.kind == RemoteExceptionKind.decodeError) {
        unawaited(controller.close());
      } else {
        scheduleReconnect();
      }
    }

    connect = () async {
      if (stopped || controller.isClosed) {
        return;
      }
      cancellation = CancelToken();
      try {
        final response = await _client.dio.get<ResponseBody>(
          path,
          cancelToken: cancellation,
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: Duration.zero,
            headers: {
              'Authorization': 'Bearer $accessToken',
              'Accept': 'text/event-stream',
              if (lastEventId != null && lastEventId!.isNotEmpty)
                'Last-Event-ID': lastEventId,
            },
          ),
        );
        if (stopped) {
          return;
        }
        final contentType = response.headers.value(Headers.contentTypeHeader);
        if (response.data == null ||
            contentType == null ||
            !contentType.toLowerCase().startsWith('text/event-stream')) {
          cancellation?.cancel();
          throw const RemoteException(kind: RemoteExceptionKind.decodeError);
        }
        final parser = RoomSseParser(lastEventId: lastEventId);
        subscription = response.data!.stream
            .cast<List<int>>()
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .listen(
          (line) {
            final message = parser.addLine(line);
            final retry = parser.retryMilliseconds;
            if (retry != null) {
              reconnectDelay = Duration(milliseconds: retry.clamp(1000, 30000));
            }
            if (message != null && !stopped) {
              // Advance only after a complete event has been received.
              lastEventId = message.id;
              controller.add(message);
            }
          },
          onError: (Object error, StackTrace stackTrace) => fail(error, stackTrace),
          onDone: scheduleReconnect,
          cancelOnError: true,
        );
        if (controller.isPaused) {
          subscription?.pause();
        }
      } catch (error, stackTrace) {
        fail(error, stackTrace);
      }
    };

    controller = StreamController<RoomSseMessage>(
      onListen: () => unawaited(connect()),
      onPause: () => subscription?.pause(),
      onResume: () => subscription?.resume(),
      onCancel: () async {
        stopped = true;
        reconnectTimer?.cancel();
        cancellation?.cancel();
        await subscription?.cancel();
      },
    );
    return controller.stream;
  }
}
