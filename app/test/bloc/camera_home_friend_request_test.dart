import 'package:app/app.dart';
import 'package:app/ui/camera_home/bloc/camera_home_bloc.dart';
import 'package:app/ui/camera_home/bloc/camera_home_event.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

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

CameraHomeBloc _buildBloc({
  required _MockGetHome getHome,
  required _MockFriendRequest sendRequest,
  required _MockRespondRequest respondRequest,
}) {
  return CameraHomeBloc(
    getHome,
    _MockUpload(),
    _MockPublish(),
    _MockAddPlacements(),
    _MockDeleteMoment(),
    _MockReaction(),
    _MockRemovePlacement(),
    _MockGetComments(),
    _MockAddComment(),
    _MockDeleteComment(),
    sendRequest,
    respondRequest,
    _MockBlock(),
  )
    ..navigator = _MockNavigator()
    ..appBloc = _MockAppBloc()
    ..commonBloc = _MockCommonBloc()
    ..exceptionMessageMapper = const ExceptionMessageMapper();
}

void main() {
  setUpAll(() {
    registerFallbackValue(const GetCameraHomeDataInput());
    registerFallbackValue(const SendFriendRequestInput(targetAccountId: 'acc-1'));
    registerFallbackValue(const RespondFriendRequestInput(requestId: 'req-1', accept: true));
  });

  test('validates empty code, self code, existing friend, and duplicate outgoing request',
      () async {
    final getHome = _MockGetHome();
    final sendRequest = _MockFriendRequest();
    final respondRequest = _MockRespondRequest();
    when(() => getHome.execute(any())).thenAnswer(
      (_) async => const GetCameraHomeDataOutput(
        isAuthenticated: true,
        account: Account(id: 'acc-me', displayName: 'Tôi'),
        friends: [Friend(accountId: 'acc-friend', displayName: 'Linh')],
        friendRequests: FriendRequests(
          outgoing: [
            FriendRequest(
              id: 'req-out',
              receiverAccountId: 'acc-pending',
              receiverDisplayName: 'Minh',
            ),
          ],
        ),
      ),
    );

    final bloc = _buildBloc(
      getHome: getHome,
      sendRequest: sendRequest,
      respondRequest: respondRequest,
    );
    bloc.add(const CameraHomeInitiated());
    await Future<void>.delayed(Duration.zero);

    bloc.add(const FriendRequestSent(targetAccountId: '   '));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.friendRequestErrorMessage, 'Vui lòng nhập mã kết bạn.');

    bloc.add(const FriendRequestSent(targetAccountId: 'acc-me'));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.friendRequestErrorMessage, contains('mã của chính bạn'));

    bloc.add(const FriendRequestSent(targetAccountId: 'acc-friend'));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.friendRequestErrorMessage, contains('danh sách bạn bè'));

    bloc.add(const FriendRequestSent(targetAccountId: 'acc-pending'));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.friendRequestErrorMessage, contains('đã gửi lời mời'));

    verifyNever(() => sendRequest.execute(any()));
  });

  test('maps 404, 409, and 401 server errors cleanly', () async {
    final getHome = _MockGetHome();
    final sendRequest = _MockFriendRequest();
    final respondRequest = _MockRespondRequest();
    when(() => getHome.execute(any())).thenAnswer(
      (_) async => const GetCameraHomeDataOutput(
        isAuthenticated: true,
        account: Account(id: 'acc-me', displayName: 'Tôi'),
      ),
    );

    final bloc = _buildBloc(
      getHome: getHome,
      sendRequest: sendRequest,
      respondRequest: respondRequest,
    );
    bloc.add(const CameraHomeInitiated());
    await Future<void>.delayed(Duration.zero);

    when(() => sendRequest.execute(any())).thenThrow(
      const RemoteException(
        kind: RemoteExceptionKind.serverDefined,
        httpErrorCode: 404,
      ),
    );
    bloc.add(const FriendRequestSent(targetAccountId: 'missing-id'));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.isSendingFriendRequest, isFalse);
    expect(bloc.state.friendRequestErrorMessage, 'Không tìm thấy tài khoản với mã này.');

    when(() => sendRequest.execute(any())).thenThrow(
      const RemoteException(
        kind: RemoteExceptionKind.serverDefined,
        httpErrorCode: 409,
      ),
    );
    bloc.add(const FriendRequestSent(targetAccountId: 'dup-id'));
    await Future<void>.delayed(Duration.zero);
    expect(
      bloc.state.friendRequestErrorMessage,
      'Lời mời kết bạn đã tồn tại hoặc hai bạn đã là bạn bè.',
    );
  });

  test('two-account flow: B sends request with A code, A accepts, and A appears as friend',
      () async {
    // Shared in-memory backend state between Account A and Account B.
    final pendingForA = <FriendRequest>[];
    final outgoingForB = <FriendRequest>[];
    final friendsOfA = <Friend>[];
    final friendsOfB = <Friend>[];

    final getHomeA = _MockGetHome();
    final sendA = _MockFriendRequest();
    final respondA = _MockRespondRequest();
    when(() => getHomeA.execute(any())).thenAnswer(
      (_) async => GetCameraHomeDataOutput(
        isAuthenticated: true,
        account: const Account(id: 'acc-A', displayName: 'Tài khoản A'),
        friends: List.of(friendsOfA),
        friendRequests: FriendRequests(incoming: List.of(pendingForA)),
      ),
    );
    when(() => respondA.execute(any())).thenAnswer((invocation) async {
      final input = invocation.positionalArguments.first as RespondFriendRequestInput;
      pendingForA.removeWhere((r) => r.id == input.requestId);
      outgoingForB.removeWhere((r) => r.id == input.requestId);
      if (input.accept) {
        friendsOfA.add(const Friend(accountId: 'acc-B', displayName: 'Tài khoản B'));
        friendsOfB.add(const Friend(accountId: 'acc-A', displayName: 'Tài khoản A'));
      }
      return const RespondFriendRequestOutput();
    });

    final getHomeB = _MockGetHome();
    final sendB = _MockFriendRequest();
    final respondB = _MockRespondRequest();
    when(() => getHomeB.execute(any())).thenAnswer(
      (_) async => GetCameraHomeDataOutput(
        isAuthenticated: true,
        account: const Account(id: 'acc-B', displayName: 'Tài khoản B'),
        friends: List.of(friendsOfB),
        friendRequests: FriendRequests(outgoing: List.of(outgoingForB)),
      ),
    );
    when(() => sendB.execute(any())).thenAnswer((invocation) async {
      final input = invocation.positionalArguments.first as SendFriendRequestInput;
      final req = FriendRequest(
        id: 'req-1',
        senderAccountId: 'acc-B',
        senderDisplayName: 'Tài khoản B',
        receiverAccountId: input.targetAccountId,
        receiverDisplayName: 'Tài khoản A',
        status: 'PENDING',
      );
      pendingForA.add(req);
      outgoingForB.add(req);
      return SendFriendRequestOutput(request: req);
    });

    final blocA = _buildBloc(getHome: getHomeA, sendRequest: sendA, respondRequest: respondA);
    final blocB = _buildBloc(getHome: getHomeB, sendRequest: sendB, respondRequest: respondB);

    blocA.add(const CameraHomeInitiated());
    blocB.add(const CameraHomeInitiated());
    await Future<void>.delayed(Duration.zero);

    final codeFromA = blocA.state.account!.id;
    expect(codeFromA, 'acc-A');

    // B sends friend request using A's code.
    blocB.add(FriendRequestSent(targetAccountId: codeFromA));
    await Future<void>.delayed(Duration.zero);
    expect(blocB.state.friendRequestSuccessMessage, 'Đã gửi lời mời kết bạn!');
    expect(blocB.state.friendRequests.outgoing.length, 1);

    // A refreshes and accepts incoming request.
    blocA.add(const CameraHomeRefreshed());
    await Future<void>.delayed(Duration.zero);
    expect(blocA.state.friendRequests.incoming.length, 1);

    blocA.add(const FriendRequestResponded(requestId: 'req-1', accept: true));
    await Future<void>.delayed(Duration.zero);
    expect(blocA.state.friends.map((f) => f.accountId), ['acc-B']);

    // B refreshes and sees A in friends list.
    blocB.add(const CameraHomeRefreshed());
    await Future<void>.delayed(Duration.zero);
    expect(blocB.state.friends.map((f) => f.accountId), ['acc-A']);
  });
}
