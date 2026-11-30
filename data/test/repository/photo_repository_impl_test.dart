import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRoomRepositoryContext extends Mock implements RoomRepositoryContext {}

class _MockPhotoApiService extends Mock implements PhotoApiService {}

class _MockApiRoomAlbumDataMapper extends Mock implements ApiRoomAlbumDataMapper {}

class _MockApiPhotoPlacementDataMapper extends Mock implements ApiPhotoPlacementDataMapper {}

class _MockApiPhotoCommentDataMapper extends Mock implements ApiPhotoCommentDataMapper {}

void main() {
  late _MockRoomRepositoryContext context;
  late _MockPhotoApiService service;
  late _MockApiRoomAlbumDataMapper albumMapper;
  late _MockApiPhotoPlacementDataMapper placementMapper;
  late _MockApiPhotoCommentDataMapper commentMapper;
  late PhotoRepositoryImpl repository;

  setUp(() {
    context = _MockRoomRepositoryContext();
    service = _MockPhotoApiService();
    albumMapper = _MockApiRoomAlbumDataMapper();
    placementMapper = _MockApiPhotoPlacementDataMapper();
    commentMapper = _MockApiPhotoCommentDataMapper();
    repository = PhotoRepositoryImpl(
      context,
      service,
      albumMapper,
      placementMapper,
      commentMapper,
    );
  });

  test('getRoomAlbum fetches with optionalUnifiedToken and maps entity', () async {
    const raw = ApiRoomAlbumData(id: 'alb-1', roomId: 'room-1');
    const entity = RoomAlbum(id: 'alb-1', roomId: 'room-1');

    when(() => context.optionalUnifiedToken(preferredRoomId: 'room-1'))
        .thenAnswer((_) async => 'tok-1');
    when(() => service.getRoomAlbum(roomId: 'room-1', accessToken: 'tok-1'))
        .thenAnswer((_) async => raw);
    when(() => albumMapper.mapToEntity(raw)).thenReturn(entity);

    final result = await repository.getRoomAlbum(roomId: 'room-1');

    expect(result, entity);
  });

  test('getAlbumPhotos fetches with unifiedToken and maps list', () async {
    const rawList = [ApiPhotoPlacementData(placementId: 'pl-1')];
    const entities = [PhotoPlacement(placementId: 'pl-1')];

    when(() => context.unifiedToken()).thenAnswer((_) async => 'tok-u');
    when(() => service.getAlbumPhotos(albumId: 'alb-1', accessToken: 'tok-u'))
        .thenAnswer((_) async => rawList);
    when(() => placementMapper.mapToListEntity(rawList)).thenReturn(entities);

    final result = await repository.getAlbumPhotos(albumId: 'alb-1');

    expect(result, entities);
  });

  test('updateAlbumPolicy sends mode.serverValue and maps updated album', () async {
    const raw = ApiRoomAlbumData(id: 'alb-1', policyMode: 'WINDOWED', windowHours: 48);
    const entity = RoomAlbum(
      id: 'alb-1',
      policyMode: AlbumPolicyMode.windowed,
      windowHours: 48,
    );

    when(() => context.unifiedToken()).thenAnswer((_) async => 'tok-u');
    when(
      () => service.updateAlbumPolicy(
        albumId: 'alb-1',
        mode: 'WINDOWED',
        windowHours: 48,
        accessToken: 'tok-u',
      ),
    ).thenAnswer((_) async => raw);
    when(() => albumMapper.mapToEntity(raw)).thenReturn(entity);

    final result = await repository.updateAlbumPolicy(
      albumId: 'alb-1',
      mode: AlbumPolicyMode.windowed,
      windowHours: 48,
    );

    expect(result, entity);
  });

  test('getAlbumComments, addAlbumComment, deleteAlbumComment delegate cleanly', () async {
    const rawComment = ApiPhotoCommentData(id: 'c-1', text: 'Vui quá');
    const comment = PhotoComment(id: 'c-1', text: 'Vui quá');

    when(() => context.unifiedToken()).thenAnswer((_) async => 'tok-u');
    when(() => service.getAlbumComments(albumId: 'alb-1', accessToken: 'tok-u'))
        .thenAnswer((_) async => [rawComment]);
    when(() => commentMapper.mapToListEntity([rawComment])).thenReturn([comment]);
    when(
      () => service.addAlbumComment(
        albumId: 'alb-1',
        text: 'Vui quá',
        clientMutationId: 'mut-1',
        accessToken: 'tok-u',
      ),
    ).thenAnswer((_) async => rawComment);
    when(() => commentMapper.mapToEntity(rawComment)).thenReturn(comment);
    when(() => service.deleteAlbumComment(commentId: 'c-1', accessToken: 'tok-u'))
        .thenAnswer((_) async {});

    expect(await repository.getAlbumComments(albumId: 'alb-1'), [comment]);
    expect(
      await repository.addAlbumComment(
        albumId: 'alb-1',
        text: 'Vui quá',
        clientMutationId: 'mut-1',
      ),
      comment,
    );
    await repository.deleteAlbumComment(commentId: 'c-1');
    verify(() => service.deleteAlbumComment(commentId: 'c-1', accessToken: 'tok-u')).called(1);
  });
}
