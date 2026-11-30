import '../../domain.dart';

abstract class PhotoRepository {
  Future<RoomAlbum> getRoomAlbum({required String roomId});

  Future<List<PhotoPlacement>> getAlbumPhotos({required String albumId});

  Future<RoomAlbum> updateAlbumPolicy({
    required String albumId,
    required AlbumPolicyMode mode,
    int? windowHours,
  });

  Future<List<PhotoComment>> getAlbumComments({required String albumId});

  Future<PhotoComment> addAlbumComment({
    required String albumId,
    required String text,
    required String clientMutationId,
  });

  Future<void> deleteAlbumComment({required String commentId});
}
