import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import 'room_repository_context.dart';
import 'source/api/mapper/letplay/api_moment_data_mappers.dart';
import 'source/api/mapper/letplay/api_room_album_data_mapper.dart';
import 'source/api/photo_api_service.dart';

@LazySingleton(as: PhotoRepository)
class PhotoRepositoryImpl implements PhotoRepository {
  const PhotoRepositoryImpl(
    this._context,
    this._service,
    this._albumMapper,
    this._placementMapper,
    this._commentMapper,
  );

  final RoomRepositoryContext _context;
  final PhotoApiService _service;
  final ApiRoomAlbumDataMapper _albumMapper;
  final ApiPhotoPlacementDataMapper _placementMapper;
  final ApiPhotoCommentDataMapper _commentMapper;

  @override
  Future<RoomAlbum> getRoomAlbum({required String roomId}) async {
    final token = await _context.optionalUnifiedToken(preferredRoomId: roomId);
    final data = await _service.getRoomAlbum(
      roomId: roomId,
      accessToken: token,
    );

    return _albumMapper.mapToEntity(data);
  }

  @override
  Future<List<PhotoPlacement>> getAlbumPhotos({required String albumId}) async {
    final token = await _context.unifiedToken();
    final data = await _service.getAlbumPhotos(
      albumId: albumId,
      accessToken: token,
    );

    return _placementMapper.mapToListEntity(data);
  }

  @override
  Future<RoomAlbum> updateAlbumPolicy({
    required String albumId,
    required AlbumPolicyMode mode,
    int? windowHours,
  }) async {
    final token = await _context.unifiedToken();
    final data = await _service.updateAlbumPolicy(
      albumId: albumId,
      mode: mode.serverValue,
      windowHours: windowHours,
      accessToken: token,
    );

    return _albumMapper.mapToEntity(data);
  }

  @override
  Future<List<PhotoComment>> getAlbumComments({required String albumId}) async {
    final token = await _context.unifiedToken();
    final data = await _service.getAlbumComments(
      albumId: albumId,
      accessToken: token,
    );

    return _commentMapper.mapToListEntity(data);
  }

  @override
  Future<PhotoComment> addAlbumComment({
    required String albumId,
    required String text,
    required String clientMutationId,
  }) async {
    final token = await _context.unifiedToken();
    final data = await _service.addAlbumComment(
      albumId: albumId,
      text: text,
      clientMutationId: clientMutationId,
      accessToken: token,
    );

    return _commentMapper.mapToEntity(data);
  }

  @override
  Future<void> deleteAlbumComment({required String commentId}) async {
    final token = await _context.unifiedToken();
    await _service.deleteAlbumComment(
      commentId: commentId,
      accessToken: token,
    );
  }
}
