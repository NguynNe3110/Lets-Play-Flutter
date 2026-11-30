import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_conversations_use_case.freezed.dart';

@Injectable()
class GetConversationsUseCase
    extends BaseFutureUseCase<GetConversationsInput, GetConversationsOutput> {
  const GetConversationsUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<GetConversationsOutput> buildUseCase(GetConversationsInput input) async {
    final conversations = await _repository.getConversations();

    return GetConversationsOutput(conversations: conversations);
  }
}

@freezed
abstract class GetConversationsInput extends BaseInput with _$GetConversationsInput {
  const GetConversationsInput._();

  const factory GetConversationsInput() = _GetConversationsInput;
}

@freezed
abstract class GetConversationsOutput extends BaseOutput with _$GetConversationsOutput {
  const GetConversationsOutput._();

  const factory GetConversationsOutput({
    required List<Conversation> conversations,
  }) = _GetConversationsOutput;
}
