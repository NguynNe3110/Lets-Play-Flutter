import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_unread_summary_use_case.freezed.dart';

@Injectable()
class GetUnreadSummaryUseCase
    extends BaseFutureUseCase<GetUnreadSummaryInput, GetUnreadSummaryOutput> {
  const GetUnreadSummaryUseCase(this._repository);

  final SocialRepository _repository;

  @protected
  @override
  Future<GetUnreadSummaryOutput> buildUseCase(GetUnreadSummaryInput input) async {
    final summary = await _repository.getUnreadSummary();

    return GetUnreadSummaryOutput(summary: summary);
  }
}

@freezed
abstract class GetUnreadSummaryInput extends BaseInput with _$GetUnreadSummaryInput {
  const GetUnreadSummaryInput._();

  const factory GetUnreadSummaryInput() = _GetUnreadSummaryInput;
}

@freezed
abstract class GetUnreadSummaryOutput extends BaseOutput with _$GetUnreadSummaryOutput {
  const GetUnreadSummaryOutput._();

  const factory GetUnreadSummaryOutput({
    required UnreadSummary summary,
  }) = _GetUnreadSummaryOutput;
}
