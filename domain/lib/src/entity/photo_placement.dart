import 'package:freezed_annotation/freezed_annotation.dart';

import 'enum/lets_play_enum.dart';
import 'social_user.dart';

part 'photo_placement.freezed.dart';

@freezed
abstract class PhotoPlacement with _$PhotoPlacement {
  const factory PhotoPlacement({
    @Default(PhotoPlacement.defaultPlacementId) String placementId,
    @Default(PhotoPlacement.defaultMomentId) String momentId,
    @Default(PhotoPlacement.defaultKind) PlacementKind kind,
    @Default(PhotoPlacement.defaultRoomId) String? roomId,
    @Default(PhotoPlacement.defaultAlbumId) String? albumId,
    @Default(PhotoPlacement.defaultUrl) String url,
    @Default(PhotoPlacement.defaultThumbnailUrl) String? thumbnailUrl,
    @Default(PhotoPlacement.defaultCaption) String? caption,
    @Default(PhotoPlacement.defaultCreatedAt) DateTime? createdAt,
    @Default(PhotoPlacement.defaultAuthor) SocialUser author,
    @Default(PhotoPlacement.defaultReactionCount) int reactionCount,
    @Default(PhotoPlacement.defaultMyReaction) PhotoReaction? myReaction,
    @Default(PhotoPlacement.defaultCommentCount) int commentCount,
  }) = _PhotoPlacement;

  static const defaultPlacementId = '';
  static const defaultMomentId = '';
  static const defaultKind = PlacementKind.unknown;
  static const String? defaultRoomId = null;
  static const String? defaultAlbumId = null;
  static const defaultUrl = '';
  static const String? defaultThumbnailUrl = null;
  static const String? defaultCaption = null;
  static const DateTime? defaultCreatedAt = null;
  static const defaultAuthor = SocialUser();
  static const defaultReactionCount = 0;
  static const PhotoReaction? defaultMyReaction = null;
  static const defaultCommentCount = 0;
}
