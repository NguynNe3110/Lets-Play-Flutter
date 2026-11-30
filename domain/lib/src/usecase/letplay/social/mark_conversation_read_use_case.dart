import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'mark_conversation_read_use_case.freezed.dart';

@Injectable()
class MarkConversationReadUseCase
    extends BaseFutureUseCase<MarkConversationReadInput, MarkConversationReadOutput> {
  const MarkConversationReadUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<MarkConversationReadOutput> buildUseCase(MarkConversationReadInput input) async {
    await _repository.updateReadWatermark(
      conversationId: input.conversationId,
      lastReadSequence: input.lastReadSequence,
    );

    return const MarkConversationReadOutput();
  }
}

@freezed
abstract class MarkConversationReadInput extends BaseInput with _$MarkConversationReadInput {
  const MarkConversationReadInput._();

  const factory MarkConversationReadInput({
    required String conversationId,
    required int lastReadSequence,
  }) = _MarkConversationReadInput;
}

@freezed
abstract class MarkConversationReadOutput extends BaseOutput with _$MarkConversationReadOutput {
  const MarkConversationReadOutput._();

  const factory MarkConversationReadOutput() = _MarkConversationReadOutput;
}
