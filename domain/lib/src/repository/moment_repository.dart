import '../../domain.dart';

/// Media, Moments, Photo Feed, Reactions & Photo Comments Repository.
abstract class MomentRepository {
  /// GET /api/auth/me (returns null when no account session token is stored).
  Future<Account?> getCurrentAccount();

  /// POST /api/media/upload
  Future<MediaAsset> uploadMedia({
    required List<int> bytes,
    required String fileName,
    String? contentType,
    String? preferredRoomId,
  });

  /// POST /api/moments
  Future<MomentReceipt> publishMoment({
    required String clientMutationId,
    required String mediaAssetId,
    String? caption,
    PersonalAudienceMode? audienceMode,
    List<String> recipientAccountIds = const [],
    String? roomId,
  });

  /// POST /api/moments/{id}/placements
  Future<MomentReceipt> addMomentPlacements({
    required String momentId,
    required String clientMutationId,
    PersonalAudienceMode? audienceMode,
    List<String> recipientAccountIds = const [],
    String? roomId,
  });

  /// GET /api/me/moments
  Future<List<Moment>> getMyMoments();

  /// DELETE /api/moments/{id}
  Future<void> deleteMoment({
    required String momentId,
  });

  /// GET /api/photo-feed
  Future<List<PhotoPlacement>> getPhotoFeed();

  /// PUT /api/placements/{placementId}/my-reaction
  Future<void> setPhotoReaction({
    required String placementId,
    required PhotoReaction reaction,
  });

  /// DELETE /api/placements/{placementId}/my-reaction
  Future<void> removePhotoReaction({
    required String placementId,
  });

  /// DELETE /api/placements/{placementId}
  Future<void> removePlacement({
    required String placementId,
    String? reason,
  });

  /// GET /api/placements/{placementId}/comments
  Future<List<PhotoComment>> getPlacementComments({
    required String placementId,
  });

  /// POST /api/placements/{placementId}/comments
  Future<PhotoComment> addPlacementComment({
    required String placementId,
    required String text,
    required String clientMutationId,
  });

  /// DELETE /api/photo-comments/{commentId}
  Future<void> deletePhotoComment({
    required String commentId,
  });
}
