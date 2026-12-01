import 'dart:typed_data';

import 'package:app/app.dart';
import 'package:app/ui/camera_home/bloc/camera_home_bloc.dart';
import 'package:app/ui/camera_home/bloc/camera_home_event.dart';
import 'package:app/ui/camera_home/bloc/camera_home_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetHome extends Mock implements GetCameraHomeDataUseCase {}
class _MockUpload extends Mock implements UploadMediaUseCase {}
class _MockPublish extends Mock implements PublishMomentUseCase {}
class _MockAddPlacements extends Mock implements AddMomentPlacementsUseCase {}
class _MockDeleteMoment extends Mock implements DeleteMomentUseCase {}
class _MockReaction extends Mock implements TogglePhotoReactionUseCase {}
class _MockRemovePlacement extends Mock implements RemovePlacementUseCase {}
class _MockGetComments extends Mock implements GetPlacementCommentsUseCase {}
class _MockAddComment extends Mock implements AddPlacementCommentUseCase {}
class _MockDeleteComment extends Mock implements DeletePhotoCommentUseCase {}
class _MockFriendRequest extends Mock implements SendFriendRequestUseCase {}
class _MockRespondRequest extends Mock implements RespondFriendRequestUseCase {}
class _MockBlock extends Mock implements UpdateBlockStatusUseCase {}
class _MockNavigator extends Mock implements AppNavigator {}
class _MockAppBloc extends Mock implements AppBloc {}
class _MockCommonBloc extends Mock implements CommonBloc {}

void main() {
  late CameraHomeBloc bloc;
  late _MockPublish publish;
  late _MockGetHome getHome;
  late _MockUpload upload;

  setUpAll(() {
    registerFallbackValue(const GetCameraHomeDataInput());
    registerFallbackValue(
      const PublishMomentInput(clientMutationId: 'test', mediaAssetId: 'media-1'),
    );
  });

  setUp(() {
    publish = _MockPublish();
    getHome = _MockGetHome();
    upload = _MockUpload();
    when(() => publish.execute(any())).thenAnswer(
      (_) async => const PublishMomentOutput(receipt: MomentReceipt()),
    );
    when(() => getHome.execute(any())).thenAnswer(
      (_) async => const GetCameraHomeDataOutput(),
    );
    bloc = CameraHomeBloc(
      getHome,
      upload,
      publish,
      _MockAddPlacements(),
      _MockDeleteMoment(),
      _MockReaction(),
      _MockRemovePlacement(),
      _MockGetComments(),
      _MockAddComment(),
      _MockDeleteComment(),
      _MockFriendRequest(),
      _MockRespondRequest(),
      _MockBlock(),
    )
      ..navigator = _MockNavigator()
      ..appBloc = _MockAppBloc()
      ..commonBloc = _MockCommonBloc()
      ..exceptionMessageMapper = const ExceptionMessageMapper();
  });

  CameraHomeState initialState({
    PersonalAudienceMode audienceMode = PersonalAudienceMode.owner,
  }) =>
      CameraHomeState(
        viewMode: CameraHomeViewMode.capturePreview,
        draft: CaptureDraftState(
          bytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'shot.png',
          audienceMode: audienceMode,
          uploadedMediaAssetId: 'media-1',
        ),
        friends: const [
          Friend(accountId: 'linh', displayName: 'Linh'),
          Friend(accountId: 'minh', displayName: 'Minh'),
        ],
        myRooms: const [
          MyRoom(roomId: 'room-1', name: 'Đà Lạt'),
          MyRoom(roomId: 'room-2', name: 'Vũng Tàu'),
        ],
      );

  Future<void> change(CameraHomeEvent event) async {
    final next = bloc.stream.first;
    bloc.add(event);
    await next;
  }

  PublishMomentInput publishedInput() =>
      verify(() => publish.execute(captureAny())).captured.single as PublishMomentInput;

  blocTest<CameraHomeBloc, CameraHomeState>(
    'CameraDraftCaptured defaults to All friends with no room selected',
    build: () => bloc,
    act: (_) {
      bloc.add(
        CameraDraftCaptured(
          bytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'new.png',
        ),
      );
    },
    verify: (_) {
      final draft = bloc.state.draft!;
      expect(bloc.state.viewMode, CameraHomeViewMode.capturePreview);
      expect(draft.personalEnabled, isTrue);
      expect(draft.audienceMode, PersonalAudienceMode.allFriendsSnapshot);
      expect(draft.selectedFriendIds, isEmpty);
      expect(draft.roomId, isNull);
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'selecting a room on a new draft keeps All friends selected',
    build: () => bloc,
    seed: () => initialState(audienceMode: PersonalAudienceMode.allFriendsSnapshot),
    act: (_) async {
      await change(const CameraDraftRoomToggled(roomId: 'room-1'));
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, PersonalAudienceMode.allFriendsSnapshot);
      expect(input.recipientAccountIds, isEmpty);
      expect(input.roomId, 'room-1');
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'All shares with friends and never implicitly selects a room album',
    build: () => bloc,
    seed: initialState,
    act: (_) async {
      await change(const CameraDraftAllFriendsToggled());
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, PersonalAudienceMode.allFriendsSnapshot);
      expect(input.recipientAccountIds, isEmpty);
      expect(input.roomId, isNull);
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'a room can be selected alone without sharing with friends',
    build: () => bloc,
    seed: initialState,
    act: (_) async {
      await change(const CameraDraftRoomToggled(roomId: 'room-1'));
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, isNull);
      expect(input.recipientAccountIds, isEmpty);
      expect(input.roomId, 'room-1');
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'toggling All off preserves the explicitly selected room',
    build: () => bloc,
    seed: initialState,
    act: (_) async {
      await change(const CameraDraftRoomToggled(roomId: 'room-1'));
      await change(const CameraDraftAllFriendsToggled());
      expect(bloc.state.draft!.roomId, 'room-1');
      await change(const CameraDraftAllFriendsToggled());
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, isNull);
      expect(input.roomId, 'room-1');
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'choosing one friend after All sends only to that friend and the selected room',
    build: () => bloc,
    seed: initialState,
    act: (_) async {
      await change(const CameraDraftAllFriendsToggled());
      await change(const CameraDraftRoomToggled(roomId: 'room-1'));
      await change(const CameraDraftQuickFriendToggled(friendAccountId: 'linh'));
      await change(const CameraDraftRoomToggled(roomId: 'room-2'));
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, PersonalAudienceMode.selectedFriends);
      expect(input.recipientAccountIds, ['linh']);
      expect(input.roomId, 'room-2');
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'removing the last friend keeps room-only sharing without broadcasting',
    build: () => bloc,
    seed: initialState,
    act: (_) async {
      await change(const CameraDraftRoomToggled(roomId: 'room-1'));
      await change(const CameraDraftQuickFriendToggled(friendAccountId: 'linh'));
      await change(const CameraDraftQuickFriendToggled(friendAccountId: 'linh'));
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, isNull);
      expect(input.recipientAccountIds, isEmpty);
      expect(input.roomId, 'room-1');
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'deselecting the room preserves individually selected friends',
    build: () => bloc,
    seed: initialState,
    act: (_) async {
      await change(const CameraDraftQuickFriendToggled(friendAccountId: 'linh'));
      await change(const CameraDraftQuickFriendToggled(friendAccountId: 'minh'));
      await change(const CameraDraftRoomToggled(roomId: 'room-1'));
      await change(const CameraDraftRoomToggled(roomId: 'room-1'));
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, PersonalAudienceMode.selectedFriends);
      expect(input.recipientAccountIds, ['linh', 'minh']);
      expect(input.roomId, isNull);
    },
  );

  blocTest<CameraHomeBloc, CameraHomeState>(
    'no selected recipients falls back to an owner-only placement',
    build: () => bloc,
    seed: initialState,
    act: (_) async {
      await change(const CameraDraftQuickFriendToggled(friendAccountId: 'linh'));
      await change(const CameraDraftQuickFriendToggled(friendAccountId: 'linh'));
      bloc.add(const CameraMomentPublished());
    },
    verify: (_) {
      final input = publishedInput();
      expect(input.audienceMode, PersonalAudienceMode.owner);
      expect(input.recipientAccountIds, isEmpty);
      expect(input.roomId, isNull);
    },
  );

  for (final uploading in [true, false]) {
    blocTest<CameraHomeBloc, CameraHomeState>(
      'recipients cannot change while ${uploading ? 'uploading' : 'the result is unknown'}',
      build: () => bloc,
      seed: () {
        final state = initialState();
        return state.copyWith(
          isUploading: uploading,
          draft: state.draft!.copyWith(unknownResult: !uploading),
        );
      },
      act: (_) {
        bloc
          ..add(const CameraDraftAllFriendsToggled())
          ..add(const CameraDraftRoomToggled(roomId: 'room-1'))
          ..add(const CameraDraftQuickFriendToggled(friendAccountId: 'linh'));
      },
      expect: () => <CameraHomeState>[],
    );
  }
}
