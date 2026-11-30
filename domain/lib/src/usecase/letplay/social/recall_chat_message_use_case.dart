import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'recall_chat_message_use_case.freezed.dart';

@Injectable()
class RecallChatMessageUseCase
    extends BaseFutureUseCase<RecallChatMessageInput, RecallChatMessageOutput> {
  const RecallChatMessageUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<RecallChatMessageOutput> buildUseCase(RecallChatMessageInput input) async {
    await _repository.recallMessage(messageId: input.messageId);

    return const RecallChatMessageOutput();
  }
}

@freezed
abstract class RecallChatMessageInput extends BaseInput with _$RecallChatMessageInput {
  const RecallChatMessageInput._();

  const factory RecallChatMessageInput({
    required String messageId,
  }) = _RecallChatMessageInput;
}

@freezed
abstract class RecallChatMessageOutput extends BaseOutput with _$RecallChatMessageOutput {
  const RecallChatMessageOutput._();

  const factory RecallChatMessageOutput() = _RecallChatMessageOutput;
}
