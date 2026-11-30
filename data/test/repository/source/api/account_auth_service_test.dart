import 'dart:convert';
import 'dart:typed_data';

import 'package:data/data.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _GoogleIdentity extends Mock implements GoogleIdentityService {}

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Object? response;
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(jsonEncode(response), 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }
  @override
  void close({bool force = false}) {}
}

void main() {
  late RoomApiClient client;
  late _Adapter adapter;
  late _GoogleIdentity google;
  late AccountAuthService service;

  Map<String, Object?> session() => {
    'accessToken': 'account-session-token',
    'expiresAt': DateTime.now().add(const Duration(days: 30)).toUtc().toIso8601String(),
    'account': {'id': 'account-uuid', 'email': 'user@example.com', 'displayName': 'Minh'},
  };

  setUp(() {
    client = RoomApiClient();
    adapter = _Adapter();
    client.dio.httpClientAdapter = adapter;
    google = _GoogleIdentity();
    service = AccountAuthService(client, google);
  });

  test('email uses the account API and preserves UUID identity', () async {
    adapter.response = session();
    final result = await service.login(email: ' user@example.com ', password: 'password123');
    expect(adapter.requests.single.path, '/api/auth/login');
    expect(adapter.requests.single.data, {'email': 'user@example.com', 'password': 'password123'});
    expect(result.account.id, 'account-uuid');
    expect(result.accessToken, 'account-session-token');
  });

  test('registration sends the documented displayName fields', () async {
    adapter.response = session();
    await service.register(displayName: ' Minh ', email: 'user@example.com', password: 'password123');
    expect(adapter.requests.single.path, '/api/auth/register');
    expect(adapter.requests.single.data, {'displayName': 'Minh', 'email': 'user@example.com', 'password': 'password123'});
  });

  test('rejects empty credentials and expired sessions before persistence', () async {
    for (final invalid in [
      {...session(), 'accessToken': ''},
      {...session(), 'expiresAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String()},
      {...session(), 'account': {'email': 'user@example.com'}},
    ]) {
      adapter.response = invalid;
      await expectLater(service.login(email: 'user@example.com', password: 'password123'),
        throwsA(isA<RemoteException>().having((error) => error.kind, 'kind', RemoteExceptionKind.decodeError)));
    }
  });

  test('canceling Google sign-in never sends a credential or creates a session', () async {
    adapter.response = {'googleClientId': 'web-client-id'};
    when(() => google.authenticate(serverClientId: 'web-client-id')).thenAnswer((_) async => null);
    expect(await service.loginWithGoogle(), isNull);
    expect(adapter.requests.map((request) => request.path), ['/api/system/public-config']);
  });

  test('Google ID token is exchanged for a backend account session', () async {
    adapter.response = {'googleClientId': 'web-client-id'};
    when(() => google.authenticate(serverClientId: 'web-client-id')).thenAnswer((_) async {
      adapter.response = session();
      return 'google-id-token';
    });
    final result = await service.loginWithGoogle();
    expect(adapter.requests.last.path, '/api/auth/google');
    expect(adapter.requests.last.data, {'credential': 'google-id-token'});
    expect(result!.accessToken, 'account-session-token');
  });
}
