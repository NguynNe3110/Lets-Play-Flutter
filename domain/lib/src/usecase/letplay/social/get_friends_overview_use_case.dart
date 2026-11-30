import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_friends_overview_use_case.freezed.dart';

@Injectable()
class GetFriendsOverviewUseCase
    extends BaseFutureUseCase<GetFriendsOverviewInput, GetFriendsOverviewOutput> {
  const GetFriendsOverviewUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<GetFriendsOverviewOutput> buildUseCase(GetFriendsOverviewInput input) async {
    final results = await Future.wait<Object>([
      _repository.getFriends(),
      _repository.getFriendRequests(),
      _repository.getBlockedUsers(),
    ]);

    return GetFriendsOverviewOutput(
      friends: results[0] as List<Friend>,
      friendRequests: results[1] as FriendRequests,
      blockedUsers: results[2] as List<BlockedUser>,
    );
  }
}

@freezed
abstract class GetFriendsOverviewInput extends BaseInput with _$GetFriendsOverviewInput {
  const GetFriendsOverviewInput._();

  const factory GetFriendsOverviewInput() = _GetFriendsOverviewInput;
}

@freezed
abstract class GetFriendsOverviewOutput extends BaseOutput with _$GetFriendsOverviewOutput {
  const GetFriendsOverviewOutput._();

  const factory GetFriendsOverviewOutput({
    @Default(<Friend>[]) List<Friend> friends,
    @Default(FriendRequests()) FriendRequests friendRequests,
    @Default(<BlockedUser>[]) List<BlockedUser> blockedUsers,
  }) = _GetFriendsOverviewOutput;
}
