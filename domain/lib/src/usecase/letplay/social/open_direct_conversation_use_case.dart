import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'open_direct_conversation_use_case.freezed.dart';

@Injectable()
class OpenDirectConversationUseCase
    extends BaseFutureUseCase<OpenDirectConversationInput, OpenDirectConversationOutput> {
  const OpenDirectConversationUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<OpenDirectConversationOutput> buildUseCase(OpenDirectConversationInput input) async {
    final conversation = await _repository.openDirectConversation(
      peerUserId: input.peerUserId,
    );

    return OpenDirectConversationOutput(conversation: conversation);
  }
}

@freezed
abstract class OpenDirectConversationInput extends BaseInput with _$OpenDirectConversationInput {
  const OpenDirectConversationInput._();

  const factory OpenDirectConversationInput({
    required String peerUserId,
  }) = _OpenDirectConversationInput;
}

@freezed
abstract class OpenDirectConversationOutput extends BaseOutput with _$OpenDirectConversationOutput {
  const OpenDirectConversationOutput._();

  const factory OpenDirectConversationOutput({
    required Conversation conversation,
  }) = _OpenDirectConversationOutput;
}
