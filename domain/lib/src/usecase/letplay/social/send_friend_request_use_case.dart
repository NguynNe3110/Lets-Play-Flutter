import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'send_friend_request_use_case.freezed.dart';

@Injectable()
class SendFriendRequestUseCase
    extends BaseFutureUseCase<SendFriendRequestInput, SendFriendRequestOutput> {
  const SendFriendRequestUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<SendFriendRequestOutput> buildUseCase(SendFriendRequestInput input) async {
    final request = await _repository.sendFriendRequest(
      targetAccountId: input.targetAccountId,
    );

    return SendFriendRequestOutput(request: request);
  }
}

@freezed
abstract class SendFriendRequestInput extends BaseInput with _$SendFriendRequestInput {
  const SendFriendRequestInput._();

  const factory SendFriendRequestInput({
    required String targetAccountId,
  }) = _SendFriendRequestInput;
}

@freezed
abstract class SendFriendRequestOutput extends BaseOutput with _$SendFriendRequestOutput {
  const SendFriendRequestOutput._();

  const factory SendFriendRequestOutput({
    required FriendRequest request,
  }) = _SendFriendRequestOutput;
}
