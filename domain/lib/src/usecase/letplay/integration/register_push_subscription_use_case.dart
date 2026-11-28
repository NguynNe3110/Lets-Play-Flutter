import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'register_push_subscription_use_case.freezed.dart';

@Injectable()
class RegisterPushSubscriptionUseCase
    extends BaseFutureUseCase<RegisterPushSubscriptionInput, RegisterPushSubscriptionOutput> {
  const RegisterPushSubscriptionUseCase(this._repository);

  final RoomIntegrationRepository _repository;

  @protected
  @override
  Future<RegisterPushSubscriptionOutput> buildUseCase(RegisterPushSubscriptionInput input) async {
    await _repository.registerPushSubscription(
      roomId: input.roomId,
      endpoint: input.endpoint,
      p256dh: input.p256dh,
      auth: input.auth,
    );

    return const RegisterPushSubscriptionOutput();
  }
}

@freezed
abstract class RegisterPushSubscriptionInput extends BaseInput with _$RegisterPushSubscriptionInput {
  const RegisterPushSubscriptionInput._();

  const factory RegisterPushSubscriptionInput({
    required String roomId,
    required String endpoint,
    required String p256dh,
    required String auth,
  }) = _RegisterPushSubscriptionInput;
}

@freezed
abstract class RegisterPushSubscriptionOutput extends BaseOutput with _$RegisterPushSubscriptionOutput {
  const RegisterPushSubscriptionOutput._();

  const factory RegisterPushSubscriptionOutput() = _RegisterPushSubscriptionOutput;
}
