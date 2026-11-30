import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_moment_data.freezed.dart';
part 'api_moment_data.g.dart';

@freezed
abstract class ApiAccountData with _$ApiAccountData {
  const ApiAccountData._();

  const factory ApiAccountData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'displayName') String? displayName,
  }) = _ApiAccountData;

  factory ApiAccountData.fromJson(Map<String, dynamic> json) =>
      _$ApiAccountDataFromJson(json);
}

@freezed
abstract class ApiSocialUserData with _$ApiSocialUserData {
  const ApiSocialUserData._();

  const factory ApiSocialUserData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'avatarUrl') String? avatarUrl,
  }) = _ApiSocialUserData;

  factory ApiSocialUserData.fromJson(Map<String, dynamic> json) =>
      _$ApiSocialUserDataFromJson(json);
}

@freezed
abstract class ApiMediaAssetData with _$ApiMediaAssetData {
  const ApiMediaAssetData._();

  const factory ApiMediaAssetData({
    @JsonKey(name: 'mediaAssetId') String? mediaAssetId,
    @JsonKey(name: 'url') String? url,
    @JsonKey(name: 'thumbnailUrl') String? thumbnailUrl,
    @JsonKey(name: 'status') String? status,
    @JsonKey(name: 'byteSize') int? byteSize,
    @JsonKey(name: 'contentType') String? contentType,
    @JsonKey(name: 'width') int? width,
    @JsonKey(name: 'height') int? height,
    @JsonKey(name: 'storageProvider') String? storageProvider,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ApiMediaAssetData;

  factory ApiMediaAssetData.fromJson(Map<String, dynamic> json) =>
      _$ApiMediaAssetDataFromJson(json);
}

@freezed
abstract class ApiMomentPlacementData with _$ApiMomentPlacementData {
  const ApiMomentPlacementData._();

  const factory ApiMomentPlacementData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'kind') String? kind,
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'albumId') String? albumId,
    @JsonKey(name: 'status') String? status,
  }) = _ApiMomentPlacementData;

  factory ApiMomentPlacementData.fromJson(Map<String, dynamic> json) =>
      _$ApiMomentPlacementDataFromJson(json);
}

@freezed
abstract class ApiMomentData with _$ApiMomentData {
  const ApiMomentData._();

  const factory ApiMomentData({
    @JsonKey(name: 'momentId') String? momentId,
    @JsonKey(name: 'mediaAssetId') String? mediaAssetId,
    @JsonKey(name: 'url') String? url,
    @JsonKey(name: 'thumbnailUrl') String? thumbnailUrl,
    @JsonKey(name: 'caption') String? caption,
    @JsonKey(name: 'status') String? status,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'publishedAt') String? publishedAt,
    @JsonKey(name: 'placements') List<ApiMomentPlacementData>? placements,
  }) = _ApiMomentData;

  factory ApiMomentData.fromJson(Map<String, dynamic> json) =>
      _$ApiMomentDataFromJson(json);
}

@freezed
abstract class ApiMomentReceiptData with _$ApiMomentReceiptData {
  const ApiMomentReceiptData._();

  const factory ApiMomentReceiptData({
    @JsonKey(name: 'momentId') String? momentId,
    @JsonKey(name: 'revision') int? revision,
    @JsonKey(name: 'publishedAt') String? publishedAt,
    @JsonKey(name: 'placements') List<ApiMomentPlacementData>? placements,
  }) = _ApiMomentReceiptData;

  factory ApiMomentReceiptData.fromJson(Map<String, dynamic> json) =>
      _$ApiMomentReceiptDataFromJson(json);
}

@freezed
abstract class ApiPhotoPlacementData with _$ApiPhotoPlacementData {
  const ApiPhotoPlacementData._();

  const factory ApiPhotoPlacementData({
    @JsonKey(name: 'placementId') String? placementId,
    @JsonKey(name: 'momentId') String? momentId,
    @JsonKey(name: 'kind') String? kind,
    @JsonKey(name: 'roomId') String? roomId,
    @JsonKey(name: 'albumId') String? albumId,
    @JsonKey(name: 'url') String? url,
    @JsonKey(name: 'thumbnailUrl') String? thumbnailUrl,
    @JsonKey(name: 'caption') String? caption,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'author') ApiSocialUserData? author,
    @JsonKey(name: 'reactionCount') int? reactionCount,
    @JsonKey(name: 'myReaction') String? myReaction,
    @JsonKey(name: 'commentCount') int? commentCount,
  }) = _ApiPhotoPlacementData;

  factory ApiPhotoPlacementData.fromJson(Map<String, dynamic> json) =>
      _$ApiPhotoPlacementDataFromJson(json);
}

@freezed
abstract class ApiPhotoCommentData with _$ApiPhotoCommentData {
  const ApiPhotoCommentData._();

  const factory ApiPhotoCommentData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'author') ApiSocialUserData? author,
    @JsonKey(name: 'text') String? text,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'writtenByMe') bool? writtenByMe,
    @JsonKey(name: 'state') String? state,
  }) = _ApiPhotoCommentData;

  factory ApiPhotoCommentData.fromJson(Map<String, dynamic> json) =>
      _$ApiPhotoCommentDataFromJson(json);
}
