import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'publish_moment_use_case.freezed.dart';

@Injectable()
class PublishMomentUseCase
    extends BaseFutureUseCase<PublishMomentInput, PublishMomentOutput> {
  const PublishMomentUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<PublishMomentOutput> buildUseCase(PublishMomentInput input) async {
    final receipt = await _repository.publishMoment(
      clientMutationId: input.clientMutationId,
      mediaAssetId: input.mediaAssetId,
      caption: input.caption,
      audienceMode: input.audienceMode,
      recipientAccountIds: input.recipientAccountIds,
      roomId: input.roomId,
    );

    return PublishMomentOutput(receipt: receipt);
  }
}

@freezed
abstract class PublishMomentInput extends BaseInput with _$PublishMomentInput {
  const PublishMomentInput._();

  const factory PublishMomentInput({
    required String clientMutationId,
    required String mediaAssetId,
    String? caption,
    PersonalAudienceMode? audienceMode,
    @Default(<String>[]) List<String> recipientAccountIds,
    String? roomId,
  }) = _PublishMomentInput;
}

@freezed
abstract class PublishMomentOutput extends BaseOutput with _$PublishMomentOutput {
  const PublishMomentOutput._();

  const factory PublishMomentOutput({
    required MomentReceipt receipt,
  }) = _PublishMomentOutput;
}
