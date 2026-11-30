import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'send_chat_message_use_case.freezed.dart';

@Injectable()
class SendChatMessageUseCase
    extends BaseFutureUseCase<SendChatMessageInput, SendChatMessageOutput> {
  const SendChatMessageUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<SendChatMessageOutput> buildUseCase(SendChatMessageInput input) async {
    final message = await _repository.sendMessage(
      conversationId: input.conversationId,
      text: input.text,
      referencePlacementId: input.referencePlacementId,
      clientMutationId: input.clientMutationId,
    );

    return SendChatMessageOutput(message: message);
  }
}

@freezed
abstract class SendChatMessageInput extends BaseInput with _$SendChatMessageInput {
  const SendChatMessageInput._();

  const factory SendChatMessageInput({
    required String conversationId,
    required String text,
    String? referencePlacementId,
    String? clientMutationId,
  }) = _SendChatMessageInput;
}

@freezed
abstract class SendChatMessageOutput extends BaseOutput with _$SendChatMessageOutput {
  const SendChatMessageOutput._();

  const factory SendChatMessageOutput({
    required ChatMessage message,
  }) = _SendChatMessageOutput;
}
