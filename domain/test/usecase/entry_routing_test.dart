import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements Repository {}

void main() {
  test('first launch shows onboarding; signed-in sessions skip it', () {
    final repository = _Repository();
    final useCase = LoadInitialResourceUseCase(repository);
    for (final (loggedIn, firstLaunch, expected) in [
      (false, true, InitialAppRoute.onboarding),
      (false, false, InitialAppRoute.login),
      (true, true, InitialAppRoute.main),
      (true, false, InitialAppRoute.main),
    ]) {
      when(() => repository.isLoggedIn).thenReturn(loggedIn);
      when(() => repository.isFirstLaunchApp).thenReturn(firstLaunch);
      expect(useCase.execute(const LoadInitialResourceInput()).initialRoutes, [expected]);
    }
  });

  test('auth input logging redacts credentials', () {
    const login = LoginInput(email: 'private@example.com', password: 'secret-password');
    const register = RegisterAccountInput(username: 'Private Name', email: 'private@example.com', password: 'secret-password', gender: Gender.other);
    expect(login.toString(), isNot(contains('secret-password')));
    expect(login.toString(), isNot(contains('private@example.com')));
    expect(register.toString(), isNot(contains('secret-password')));
    expect(register.toString(), isNot(contains('private@example.com')));
  });

  test('onboarding completion persists before leaving the introduction', () async {
    final repository = _Repository();
    when(() => repository.saveIsFirstLaunchApp(false)).thenAnswer((_) async => true);
    await SaveIsFirstLaunchAppUseCase(repository).execute(const SaveIsFirstLaunchAppInput(isFirstLaunchApp: false));
    verify(() => repository.saveIsFirstLaunchApp(false)).called(1);
  });
}
