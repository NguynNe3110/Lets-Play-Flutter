import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'upload_media_use_case.freezed.dart';

@Injectable()
class UploadMediaUseCase extends BaseFutureUseCase<UploadMediaInput, UploadMediaOutput> {
  const UploadMediaUseCase(this._repository);

  final MomentRepository _repository;

  @protected
  @override
  Future<UploadMediaOutput> buildUseCase(UploadMediaInput input) async {
    final mediaAsset = await _repository.uploadMedia(
      bytes: input.bytes,
      fileName: input.fileName,
      contentType: input.contentType,
      preferredRoomId: input.preferredRoomId,
    );

    return UploadMediaOutput(mediaAsset: mediaAsset);
  }
}

@freezed
abstract class UploadMediaInput extends BaseInput with _$UploadMediaInput {
  const UploadMediaInput._();

  const factory UploadMediaInput({
    required List<int> bytes,
    required String fileName,
    String? contentType,
    String? preferredRoomId,
  }) = _UploadMediaInput;
}

@freezed
abstract class UploadMediaOutput extends BaseOutput with _$UploadMediaOutput {
  const UploadMediaOutput._();

  const factory UploadMediaOutput({
    required MediaAsset mediaAsset,
  }) = _UploadMediaOutput;
}
