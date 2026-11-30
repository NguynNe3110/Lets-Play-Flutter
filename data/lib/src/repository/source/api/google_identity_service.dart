import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@lazySingleton
class GoogleIdentityService {
  Future<void>? _initialization;

  Future<String?> authenticate({required String serverClientId}) async {
    final google = GoogleSignIn.instance;
    try {
      final iosClientId = const String.fromEnvironment('GOOGLE_IOS_CLIENT_ID').trim();
      _initialization ??= google.initialize(
        serverClientId: serverClientId,
        clientId: iosClientId.isEmpty ? null : iosClientId,
      );
      try {
        await _initialization;
      } catch (_) {
        _initialization = null;
        rethrow;
      }
      if (!google.supportsAuthenticate()) {
        throw const RemoteException(
          kind: RemoteExceptionKind.serverDefined,
          serverError: ServerError(generalMessage: 'Thiết bị này chưa hỗ trợ đăng nhập Google.'),
        );
      }
      final user = await google.authenticate();
      final token = user.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const RemoteException(kind: RemoteExceptionKind.decodeError);
      }
      return token;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw const RemoteException(
        kind: RemoteExceptionKind.serverDefined,
        serverError: ServerError(
          generalMessage: 'Chưa thể đăng nhập Google. Hãy thử lại hoặc dùng email.',
        ),
      );
    }
  }

  Future<void> signOut() async {
    if (_initialization != null) {
      await _initialization;
      await GoogleSignIn.instance.signOut();
    }
  }
}
