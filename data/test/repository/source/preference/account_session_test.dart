import 'package:data/data.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('a valid backend session survives app restart', () async {
    final preferences = await SharedPreferences.getInstance();
    const storage = FlutterSecureStorage();
    final first = AppPreferences(preferences, storage);
    await first.init();
    await first.saveAccountSession(accessToken: 'valid-token', expiresAt: DateTime.now().add(const Duration(hours: 1)));
    final restarted = AppPreferences(preferences, storage);
    await restarted.init();
    expect(restarted.isLoggedIn, isTrue);
    expect(await restarted.accessToken, 'valid-token');
  });

  test('an expired persisted session is cleared on startup', () async {
    SharedPreferences.setMockInitialValues({
      'accountSessionExpiresAt': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
    });
    FlutterSecureStorage.setMockInitialValues({SharedPreferenceKeys.accessToken: 'expired-token'});
    final preferences = AppPreferences(await SharedPreferences.getInstance(), const FlutterSecureStorage());
    await preferences.init();
    expect(preferences.isLoggedIn, isFalse);
    expect(await preferences.accessToken, isEmpty);
  });

  test('invalid sessions never mark the account as logged in', () async {
    final preferences = AppPreferences(await SharedPreferences.getInstance(), const FlutterSecureStorage());
    await preferences.init();
    await expectLater(preferences.saveAccountSession(accessToken: '', expiresAt: DateTime.now().add(const Duration(hours: 1))), throwsArgumentError);
    expect(preferences.isLoggedIn, isFalse);
  });
}
