import 'package:freezed_annotation/freezed_annotation.dart';

part 'account.freezed.dart';

@freezed
abstract class Account with _$Account {
  const factory Account({
    @Default(Account.defaultId) String id,
    @Default(Account.defaultEmail) String email,
    @Default(Account.defaultDisplayName) String displayName,
  }) = _Account;

  static const defaultId = '';
  static const defaultEmail = '';
  static const defaultDisplayName = '';
}

@freezed
abstract class AccountSession with _$AccountSession {
  const factory AccountSession({
    @Default(AccountSession.defaultAccessToken) String accessToken,
    @Default(AccountSession.defaultExpiresAt) DateTime? expiresAt,
    @Default(AccountSession.defaultAccount) Account account,
  }) = _AccountSession;

  static const defaultAccessToken = '';
  static const DateTime? defaultExpiresAt = null;
  static const defaultAccount = Account();
}
