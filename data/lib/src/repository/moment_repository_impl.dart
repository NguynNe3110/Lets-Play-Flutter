import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import 'room_repository_context.dart';
import 'source/api/mapper/letplay/api_moment_data_mappers.dart';
import 'source/api/social_media_api_service.dart';

@LazySingleton(as: MomentRepository)
class MomentRepositoryImpl implements MomentRepository {
  const MomentRepositoryImpl(
    this._context,
    this._service,
    this._accountMapper,
    this._mediaAssetMapper,
    this._momentMapper,
    this._momentReceiptMapper,
    this._photoPlacementMapper,
    this._photoCommentMapper,
  );

  final RoomRepositoryContext _context;
  final SocialMediaApiService _service;
  final ApiAccountDataMapper _accountMapper;
  final ApiMediaAssetDataMapper _mediaAssetMapper;
  final ApiMomentDataMapper _momentMapper;
  final ApiMomentReceiptDataMapper _momentReceiptMapper;
  final ApiPhotoPlacementDataMapper _photoPlacementMapper;
  final ApiPhotoCommentDataMapper _photoCommentMapper;

  @override
  Future<Account?> getCurrentAccount() async {
    final token = await _context.optionalAccountToken();
    if (token == null) {
      return null;
    }
    final data = await _service.getCurrentAccount(accessToken: token);

    return _accountMapper.mapToEntity(data);
  }

  @override
  Future<MediaAsset> uploadMedia({
    required List<int> bytes,
    required String fileName,
    String? contentType,
    String? preferredRoomId,
  }) async {
    final token = await _context.unifiedToken(preferredRoomId: preferredRoomId);
    final data = await _service.uploadMedia(
      accessToken: token,
      bytes: bytes,
      fileName: fileName,
      contentType: contentType,
    );

    return _mediaAssetMapper.mapToEntity(data);
  }

  @override
  Future<MomentReceipt> publishMoment({
    required String clientMutationId,
    required String mediaAssetId,
    String? caption,
    PersonalAudienceMode? audienceMode,
    List<String> recipientAccountIds = const [],
    String? roomId,
  }) async {
    final token = await _context.unifiedToken(preferredRoomId: roomId);
    final personalDestination = _buildPersonalDestination(
      audienceMode: audienceMode,
      recipientAccountIds: recipientAccountIds,
    );
    final data = await _service.publishMoment(
      accessToken: token,
      clientMutationId: clientMutationId,
      mediaAssetId: mediaAssetId,
      caption: caption,
      personalDestination: personalDestination,
      roomId: roomId,
    );

    return _momentReceiptMapper.mapToEntity(data);
  }

  @override
  Future<MomentReceipt> addMomentPlacements({
    required String momentId,
    required String clientMutationId,
    PersonalAudienceMode? audienceMode,
    List<String> recipientAccountIds = const [],
    String? roomId,
  }) async {
    final token = await _context.unifiedToken(preferredRoomId: roomId);
    final personalDestination = _buildPersonalDestination(
      audienceMode: audienceMode,
      recipientAccountIds: recipientAccountIds,
    );
    final data = await _service.addMomentPlacements(
      accessToken: token,
      momentId: momentId,
      clientMutationId: clientMutationId,
      personalDestination: personalDestination,
      roomId: roomId,
    );

    return _momentReceiptMapper.mapToEntity(data);
  }

  @override
  Future<List<Moment>> getMyMoments() async {
    final token = await _context.unifiedToken();
    final data = await _service.getMyMoments(accessToken: token);

    return _momentMapper.mapToListEntity(data);
  }

  @override
  Future<void> deleteMoment({required String momentId}) async {
    final token = await _context.unifiedToken();
    await _service.deleteMoment(accessToken: token, momentId: momentId);
  }

  @override
  Future<List<PhotoPlacement>> getPhotoFeed() async {
    final token = await _context.unifiedToken();
    final data = await _service.getPhotoFeed(accessToken: token);

    return _photoPlacementMapper.mapToListEntity(data);
  }

  @override
  Future<void> setPhotoReaction({
    required String placementId,
    required PhotoReaction reaction,
  }) async {
    final token = await _context.unifiedToken();
    await _service.setPhotoReaction(
      accessToken: token,
      placementId: placementId,
      reactionType: reaction.serverValue,
    );
  }

  @override
  Future<void> removePhotoReaction({required String placementId}) async {
    final token = await _context.unifiedToken();
    await _service.removePhotoReaction(
      accessToken: token,
      placementId: placementId,
    );
  }

  @override
  Future<void> removePlacement({
    required String placementId,
    String? reason,
  }) async {
    final token = await _context.unifiedToken();
    await _service.removePlacement(
      accessToken: token,
      placementId: placementId,
      reason: reason,
    );
  }

  @override
  Future<List<PhotoComment>> getPlacementComments({
    required String placementId,
  }) async {
    final token = await _context.unifiedToken();
    final data = await _service.getPlacementComments(
      accessToken: token,
      placementId: placementId,
    );

    return _photoCommentMapper.mapToListEntity(data);
  }

  @override
  Future<PhotoComment> addPlacementComment({
    required String placementId,
    required String text,
    required String clientMutationId,
  }) async {
    final token = await _context.unifiedToken();
    final data = await _service.addPlacementComment(
      accessToken: token,
      placementId: placementId,
      text: text,
      clientMutationId: clientMutationId,
    );

    return _photoCommentMapper.mapToEntity(data);
  }

  @override
  Future<void> deletePhotoComment({required String commentId}) async {
    final token = await _context.unifiedToken();
    await _service.deletePhotoComment(
      accessToken: token,
      commentId: commentId,
    );
  }

  Map<String, dynamic>? _buildPersonalDestination({
    required PersonalAudienceMode? audienceMode,
    required List<String> recipientAccountIds,
  }) {
    if (audienceMode == null || audienceMode == PersonalAudienceMode.unknown) {
      return null;
    }

    return {
      'audienceMode': audienceMode.serverValue,
      if (audienceMode == PersonalAudienceMode.selectedFriends)
        'recipientAccountIds': recipientAccountIds,
    };
  }
}
