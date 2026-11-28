import 'package:freezed_annotation/freezed_annotation.dart';

import 'enum/lets_play_enum.dart';

part 'moment.freezed.dart';

@freezed
abstract class Moment with _$Moment {
  const factory Moment({
    @Default(Moment.defaultMomentId) String momentId,
    @Default(Moment.defaultMediaAssetId) String mediaAssetId,
    @Default(Moment.defaultUrl) String url,
    @Default(Moment.defaultThumbnailUrl) String? thumbnailUrl,
    @Default(Moment.defaultCaption) String? caption,
    @Default(Moment.defaultStatus) String status,
    @Default(Moment.defaultRevision) int revision,
    @Default(Moment.defaultPublishedAt) DateTime? publishedAt,
    @Default(Moment.defaultPlacements) List<MomentPlacement> placements,
  }) = _Moment;

  static const defaultMomentId = '';
  static const defaultMediaAssetId = '';
  static const defaultUrl = '';
  static const String? defaultThumbnailUrl = null;
  static const String? defaultCaption = null;
  static const defaultStatus = '';
  static const defaultRevision = 0;
  static const DateTime? defaultPublishedAt = null;
  static const defaultPlacements = <MomentPlacement>[];
}

@freezed
abstract class MomentReceipt with _$MomentReceipt {
  const factory MomentReceipt({
    @Default(MomentReceipt.defaultMomentId) String momentId,
    @Default(MomentReceipt.defaultRevision) int revision,
    @Default(MomentReceipt.defaultPublishedAt) DateTime? publishedAt,
    @Default(MomentReceipt.defaultPlacements) List<MomentPlacement> placements,
  }) = _MomentReceipt;

  static const defaultMomentId = '';
  static const defaultRevision = 0;
  static const DateTime? defaultPublishedAt = null;
  static const defaultPlacements = <MomentPlacement>[];
}

@freezed
abstract class MomentPlacement with _$MomentPlacement {
  const factory MomentPlacement({
    @Default(MomentPlacement.defaultId) String id,
    @Default(MomentPlacement.defaultKind) PlacementKind kind,
    @Default(MomentPlacement.defaultRoomId) String? roomId,
    @Default(MomentPlacement.defaultAlbumId) String? albumId,
    @Default(MomentPlacement.defaultStatus) String status,
  }) = _MomentPlacement;

  static const defaultId = '';
  static const defaultKind = PlacementKind.unknown;
  static const String? defaultRoomId = null;
  static const String? defaultAlbumId = null;
  static const defaultStatus = '';
}
