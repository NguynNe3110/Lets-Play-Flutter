import 'package:freezed_annotation/freezed_annotation.dart';

import 'social_user.dart';

part 'photo_comment.freezed.dart';

/// Comment shared by photo and album comment endpoints.
@freezed
abstract class PhotoComment with _$PhotoComment {
  const factory PhotoComment({
    @Default(PhotoComment.defaultId) String id,
    @Default(PhotoComment.defaultAuthor) SocialUser author,
    @Default(PhotoComment.defaultText) String text,
    @Default(PhotoComment.defaultCreatedAt) DateTime? createdAt,
    @Default(PhotoComment.defaultWrittenByMe) bool writtenByMe,
    @Default(PhotoComment.defaultState) String state,
  }) = _PhotoComment;

  static const defaultId = '';
  static const defaultAuthor = SocialUser();
  static const defaultText = '';
  static const DateTime? defaultCreatedAt = null;
  static const defaultWrittenByMe = false;
  static const defaultState = '';
}
