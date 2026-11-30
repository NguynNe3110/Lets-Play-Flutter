import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_conversation_messages_use_case.freezed.dart';

@Injectable()
class GetConversationMessagesUseCase
    extends BaseFutureUseCase<GetConversationMessagesInput, GetConversationMessagesOutput> {
  const GetConversationMessagesUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<GetConversationMessagesOutput> buildUseCase(
    GetConversationMessagesInput input,
  ) async {
    final messages = await _repository.getConversationMessages(
      conversationId: input.conversationId,
    );

    return GetConversationMessagesOutput(messages: messages);
  }
}

@freezed
abstract class GetConversationMessagesInput extends BaseInput with _$GetConversationMessagesInput {
  const GetConversationMessagesInput._();

  const factory GetConversationMessagesInput({
    required String conversationId,
  }) = _GetConversationMessagesInput;
}

@freezed
abstract class GetConversationMessagesOutput extends BaseOutput
    with _$GetConversationMessagesOutput {
  const GetConversationMessagesOutput._();

  const factory GetConversationMessagesOutput({
    required List<ChatMessage> messages,
  }) = _GetConversationMessagesOutput;
}
