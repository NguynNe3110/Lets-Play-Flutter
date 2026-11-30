import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'respond_friend_request_use_case.freezed.dart';

@Injectable()
class RespondFriendRequestUseCase
    extends BaseFutureUseCase<RespondFriendRequestInput, RespondFriendRequestOutput> {
  const RespondFriendRequestUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<RespondFriendRequestOutput> buildUseCase(RespondFriendRequestInput input) async {
    if (input.accept) {
      await _repository.acceptFriendRequest(requestId: input.requestId);
    } else {
      await _repository.rejectFriendRequest(requestId: input.requestId);
    }

    return const RespondFriendRequestOutput();
  }
}

@freezed
abstract class RespondFriendRequestInput extends BaseInput with _$RespondFriendRequestInput {
  const RespondFriendRequestInput._();

  const factory RespondFriendRequestInput({
    required String requestId,
    required bool accept,
  }) = _RespondFriendRequestInput;
}

@freezed
abstract class RespondFriendRequestOutput extends BaseOutput with _$RespondFriendRequestOutput {
  const RespondFriendRequestOutput._();

  const factory RespondFriendRequestOutput() = _RespondFriendRequestOutput;
}
