import 'package:freezed_annotation/freezed_annotation.dart';

part 'social_user.freezed.dart';

@freezed
abstract class SocialUser with _$SocialUser {
  const factory SocialUser({
    @Default(SocialUser.defaultId) String id,
    @Default(SocialUser.defaultDisplayName) String displayName,
    @Default(SocialUser.defaultAvatarUrl) String? avatarUrl,
  }) = _SocialUser;

  static const defaultId = '';
  static const defaultDisplayName = '';
  static const String? defaultAvatarUrl = null;
}
