import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'client/room_api_client.dart';
import 'google_identity_service.dart';

/// Account sessions belong to the Let's Play backend, independently of Supabase.
@lazySingleton
class AccountAuthService {
  const AccountAuthService(this._client, this._googleIdentity);

  final RoomApiClient _client;
  final GoogleIdentityService _googleIdentity;

  Future<AccountSession> login({required String email, required String password}) =>
      _authenticate('/api/auth/login', {'email': email.trim(), 'password': password});

  Future<AccountSession> register({
    required String displayName,
    required String email,
    required String password,
  }) =>
      _authenticate('/api/auth/register', {
        'displayName': displayName.trim(),
        'email': email.trim(),
        'password': password,
      });

  Future<AccountSession?> loginWithGoogle() async {
    var clientId = const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID').trim();
    if (clientId.isEmpty) {
      clientId = await _client.request<String>(
            method: 'GET',
            path: '/api/system/public-config',
            decoder: (json) => json is Map<String, dynamic>
                ? (json['googleClientId'] as String?)?.trim() ?? ''
                : '',
          ) ??
          '';
    }
    if (clientId.isEmpty) {
      throw const RemoteException(
        kind: RemoteExceptionKind.serverDefined,
        serverError: ServerError(
          generalMessage: 'Đăng nhập Google chưa sẵn sàng. Bạn có thể đăng nhập bằng email.',
        ),
      );
    }
    final credential = await _googleIdentity.authenticate(serverClientId: clientId);
    if (credential == null) {
      return null;
    }
    return _authenticate('/api/auth/google', {'credential': credential});
  }

  Future<void> logout(String token) async {
    try {
      if (token.isNotEmpty) {
        await _client.request<void>(
          method: 'POST',
          path: '/api/auth/logout',
          headers: {'Authorization': 'Bearer $token'},
        );
      }
    } finally {
      await _googleIdentity.signOut();
    }
  }

  Future<AccountSession> _authenticate(String path, Map<String, dynamic> body) async {
    final session = await _client.request<AccountSession>(
      method: 'POST',
      path: path,
      body: body,
      decoder: (json) {
        if (json is! Map<String, dynamic> || json['account'] is! Map<String, dynamic>) {
          throw const FormatException('Invalid account session');
        }
        final account = json['account'] as Map<String, dynamic>;
        final token = json['accessToken'] as String?;
        final expiresAt = DateTime.tryParse(json['expiresAt'] as String? ?? '');
        final id = account['id'] as String?;
        final email = account['email'] as String?;
        if (token == null || token.isEmpty || id == null || id.isEmpty ||
            email == null || email.isEmpty || expiresAt == null ||
            !expiresAt.isAfter(DateTime.now())) {
          throw const FormatException('Invalid account session');
        }
        return AccountSession(
          accessToken: token,
          expiresAt: expiresAt,
          account: Account(
            id: id,
            email: email,
            displayName: account['displayName'] as String? ?? '',
          ),
        );
      },
    );
    if (session == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
    return session;
  }
}
