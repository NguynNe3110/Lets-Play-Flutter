import 'package:freezed_annotation/freezed_annotation.dart';

part 'media_asset.freezed.dart';

/// Uploaded media metadata. Status/provider strings preserve backend values.
@freezed
abstract class MediaAsset with _$MediaAsset {
  const factory MediaAsset({
    @Default(MediaAsset.defaultMediaAssetId) String mediaAssetId,
    @Default(MediaAsset.defaultUrl) String url,
    @Default(MediaAsset.defaultThumbnailUrl) String? thumbnailUrl,
    @Default(MediaAsset.defaultStatus) String status,
    @Default(MediaAsset.defaultByteSize) int byteSize,
    @Default(MediaAsset.defaultContentType) String contentType,
    @Default(MediaAsset.defaultWidth) int? width,
    @Default(MediaAsset.defaultHeight) int? height,
    @Default(MediaAsset.defaultStorageProvider) String storageProvider,
    @Default(MediaAsset.defaultCreatedAt) DateTime? createdAt,
  }) = _MediaAsset;

  static const defaultMediaAssetId = '';
  static const defaultUrl = '';
  static const String? defaultThumbnailUrl = null;
  static const defaultStatus = '';
  static const defaultByteSize = 0;
  static const defaultContentType = '';
  static const int? defaultWidth = null;
  static const int? defaultHeight = null;
  static const defaultStorageProvider = '';
  static const DateTime? defaultCreatedAt = null;
}
