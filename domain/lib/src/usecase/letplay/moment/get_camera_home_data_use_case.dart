import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../../domain.dart';

part 'get_camera_home_data_use_case.freezed.dart';

@Injectable()
class GetCameraHomeDataUseCase
    extends BaseFutureUseCase<GetCameraHomeDataInput, GetCameraHomeDataOutput> {
  const GetCameraHomeDataUseCase(
    this._momentRepository,
    this._socialRepository,
    this._roomMembershipRepository,
  );

  final MomentRepository _momentRepository;
  final SocialRepository _socialRepository;
  final RoomMembershipRepository _roomMembershipRepository;

  @protected
  @override
  Future<GetCameraHomeDataOutput> buildUseCase(GetCameraHomeDataInput input) async {
    try {
      final accountFuture = _guardOptional(_momentRepository.getCurrentAccount, null);
      final feedFuture = _momentRepository.getPhotoFeed();
      final myMomentsFuture = _momentRepository.getMyMoments();
      final friendsFuture = _socialRepository.getFriends();
      final friendRequestsFuture = _socialRepository.getFriendRequests();
      final blockedFuture = _socialRepository.getBlockedUsers();
      final roomsFuture = _guardOptional(_roomMembershipRepository.getMyRooms, const <MyRoom>[]);
      final unreadFuture = _guardOptional(
        _socialRepository.getUnreadSummary,
        const UnreadSummary(),
      );

      final results = await Future.wait<Object?>([
        accountFuture,
        feedFuture,
        myMomentsFuture,
        friendsFuture,
        friendRequestsFuture,
        blockedFuture,
        roomsFuture,
        unreadFuture,
      ]);

      return GetCameraHomeDataOutput(
        isAuthenticated: true,
        account: results[0] as Account?,
        feed: results[1]! as List<PhotoPlacement>,
        myMoments: results[2]! as List<Moment>,
        friends: results[3]! as List<Friend>,
        friendRequests: results[4]! as FriendRequests,
        blockedUsers: results[5]! as List<BlockedUser>,
        myRooms: results[6]! as List<MyRoom>,
        unreadSummary: results[7]! as UnreadSummary,
      );
    } on RemoteException catch (e) {
      if (e.httpErrorCode == 401) {
        return const GetCameraHomeDataOutput(isAuthenticated: false);
      }
      rethrow;
    }
  }

  Future<T> _guardOptional<T>(Future<T> Function() action, T fallback) async {
    try {
      return await action();
    } on RemoteException catch (e) {
      if (e.httpErrorCode == 401 || e.httpErrorCode == 403 || e.httpErrorCode == 404) {
        return fallback;
      }
      rethrow;
    }
  }
}

@freezed
abstract class GetCameraHomeDataInput extends BaseInput with _$GetCameraHomeDataInput {
  const GetCameraHomeDataInput._();

  const factory GetCameraHomeDataInput() = _GetCameraHomeDataInput;
}

@freezed
abstract class GetCameraHomeDataOutput extends BaseOutput with _$GetCameraHomeDataOutput {
  const GetCameraHomeDataOutput._();

  const factory GetCameraHomeDataOutput({
    @Default(false) bool isAuthenticated,
    Account? account,
    @Default(<PhotoPlacement>[]) List<PhotoPlacement> feed,
    @Default(<Moment>[]) List<Moment> myMoments,
    @Default(<Friend>[]) List<Friend> friends,
    @Default(FriendRequests()) FriendRequests friendRequests,
    @Default(<BlockedUser>[]) List<BlockedUser> blockedUsers,
    @Default(<MyRoom>[]) List<MyRoom> myRooms,
    @Default(UnreadSummary()) UnreadSummary unreadSummary,
  }) = _GetCameraHomeDataOutput;
}
