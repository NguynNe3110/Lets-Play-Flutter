import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../client/room_api_client.dart';
import '../../model/letplay/api_moment_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiAccountDataMapper extends BaseDataMapper<ApiAccountData, Account> {
  @override
  Account mapToEntity(ApiAccountData? data) {
    return Account(
      id: data?.id ?? Account.defaultId,
      email: data?.email ?? Account.defaultEmail,
      displayName: data?.displayName ?? Account.defaultDisplayName,
    );
  }
}

@Injectable()
class ApiSocialUserDataMapper extends BaseDataMapper<ApiSocialUserData, SocialUser> {
  ApiSocialUserDataMapper(this._client);

  final RoomApiClient _client;

  @override
  SocialUser mapToEntity(ApiSocialUserData? data) {
    final resolvedAvatar = _client.resolveMediaUrl(data?.avatarUrl);

    return SocialUser(
      id: data?.id ?? SocialUser.defaultId,
      displayName: data?.displayName ?? SocialUser.defaultDisplayName,
      avatarUrl: resolvedAvatar.isEmpty ? null : resolvedAvatar,
    );
  }
}

@Injectable()
class ApiMediaAssetDataMapper extends BaseDataMapper<ApiMediaAssetData, MediaAsset> {
  ApiMediaAssetDataMapper(this._client);

  final RoomApiClient _client;

  @override
  MediaAsset mapToEntity(ApiMediaAssetData? data) {
    final resolvedThumb = _client.resolveMediaUrl(data?.thumbnailUrl);

    return MediaAsset(
      mediaAssetId: data?.mediaAssetId ?? MediaAsset.defaultMediaAssetId,
      url: _client.resolveMediaUrl(data?.url),
      thumbnailUrl: resolvedThumb.isEmpty ? null : resolvedThumb,
      status: data?.status ?? MediaAsset.defaultStatus,
      byteSize: data?.byteSize ?? MediaAsset.defaultByteSize,
      contentType: data?.contentType ?? MediaAsset.defaultContentType,
      width: data?.width,
      height: data?.height,
      storageProvider: data?.storageProvider ?? MediaAsset.defaultStorageProvider,
      createdAt: parseRoomInstant(data?.createdAt),
    );
  }
}

@Injectable()
class ApiMomentPlacementDataMapper
    extends BaseDataMapper<ApiMomentPlacementData, MomentPlacement> {
  @override
  MomentPlacement mapToEntity(ApiMomentPlacementData? data) {
    return MomentPlacement(
      id: data?.id ?? MomentPlacement.defaultId,
      kind: PlacementKind.values.firstWhere(
        (value) => value.serverValue == data?.kind,
        orElse: () => MomentPlacement.defaultKind,
      ),
      roomId: data?.roomId,
      albumId: data?.albumId,
      status: data?.status ?? MomentPlacement.defaultStatus,
    );
  }
}

@Injectable()
class ApiMomentDataMapper extends BaseDataMapper<ApiMomentData, Moment> {
  ApiMomentDataMapper(this._client, this._placementMapper);

  final RoomApiClient _client;
  final ApiMomentPlacementDataMapper _placementMapper;

  @override
  Moment mapToEntity(ApiMomentData? data) {
    final resolvedThumb = _client.resolveMediaUrl(data?.thumbnailUrl);

    return Moment(
      momentId: data?.momentId ?? Moment.defaultMomentId,
      mediaAssetId: data?.mediaAssetId ?? Moment.defaultMediaAssetId,
      url: _client.resolveMediaUrl(data?.url),
      thumbnailUrl: resolvedThumb.isEmpty ? null : resolvedThumb,
      caption: data?.caption,
      status: data?.status ?? Moment.defaultStatus,
      revision: data?.revision ?? Moment.defaultRevision,
      publishedAt: parseRoomInstant(data?.publishedAt),
      placements: _placementMapper.mapToListEntity(data?.placements),
    );
  }
}

@Injectable()
class ApiMomentReceiptDataMapper extends BaseDataMapper<ApiMomentReceiptData, MomentReceipt> {
  ApiMomentReceiptDataMapper(this._placementMapper);

  final ApiMomentPlacementDataMapper _placementMapper;

  @override
  MomentReceipt mapToEntity(ApiMomentReceiptData? data) {
    return MomentReceipt(
      momentId: data?.momentId ?? MomentReceipt.defaultMomentId,
      revision: data?.revision ?? MomentReceipt.defaultRevision,
      publishedAt: parseRoomInstant(data?.publishedAt),
      placements: _placementMapper.mapToListEntity(data?.placements),
    );
  }
}

@Injectable()
class ApiPhotoPlacementDataMapper extends BaseDataMapper<ApiPhotoPlacementData, PhotoPlacement> {
  ApiPhotoPlacementDataMapper(this._client, this._userMapper);

  final RoomApiClient _client;
  final ApiSocialUserDataMapper _userMapper;

  @override
  PhotoPlacement mapToEntity(ApiPhotoPlacementData? data) {
    final resolvedThumb = _client.resolveMediaUrl(data?.thumbnailUrl);
    final rawReaction = data?.myReaction;
    final parsedReaction = rawReaction == null || rawReaction.isEmpty
        ? null
        : PhotoReaction.values.firstWhere(
            (value) => value.serverValue == rawReaction,
            orElse: () => PhotoReaction.unknown,
          );

    return PhotoPlacement(
      placementId: data?.placementId ?? PhotoPlacement.defaultPlacementId,
      momentId: data?.momentId ?? PhotoPlacement.defaultMomentId,
      kind: PlacementKind.values.firstWhere(
        (value) => value.serverValue == data?.kind,
        orElse: () => PhotoPlacement.defaultKind,
      ),
      roomId: data?.roomId,
      albumId: data?.albumId,
      url: _client.resolveMediaUrl(data?.url),
      thumbnailUrl: resolvedThumb.isEmpty ? null : resolvedThumb,
      caption: data?.caption,
      createdAt: parseRoomInstant(data?.createdAt),
      author: _userMapper.mapToEntity(data?.author),
      reactionCount: data?.reactionCount ?? PhotoPlacement.defaultReactionCount,
      myReaction: parsedReaction,
      commentCount: data?.commentCount ?? PhotoPlacement.defaultCommentCount,
    );
  }
}

@Injectable()
class ApiPhotoCommentDataMapper extends BaseDataMapper<ApiPhotoCommentData, PhotoComment> {
  ApiPhotoCommentDataMapper(this._userMapper);

  final ApiSocialUserDataMapper _userMapper;

  @override
  PhotoComment mapToEntity(ApiPhotoCommentData? data) {
    return PhotoComment(
      id: data?.id ?? PhotoComment.defaultId,
      author: _userMapper.mapToEntity(data?.author),
      text: data?.text ?? PhotoComment.defaultText,
      createdAt: parseRoomInstant(data?.createdAt),
      writtenByMe: data?.writtenByMe ?? PhotoComment.defaultWrittenByMe,
      state: data?.state ?? PhotoComment.defaultState,
    );
  }
}
