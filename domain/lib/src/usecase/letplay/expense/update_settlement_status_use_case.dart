import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_settlement_status_use_case.freezed.dart';

@Injectable()
class UpdateSettlementStatusUseCase
    extends BaseFutureUseCase<UpdateSettlementStatusInput, UpdateSettlementStatusOutput> {
  const UpdateSettlementStatusUseCase(this._repository);

  final RoomExpenseRepository _repository;

  @protected
  @override
  Future<UpdateSettlementStatusOutput> buildUseCase(UpdateSettlementStatusInput input) async {
    final expenses = await _repository.updateSettlementStatus(
      roomId: input.roomId,
      settlementId: input.settlementId,
      status: input.status,
    );

    return UpdateSettlementStatusOutput(expenses: expenses);
  }
}

@freezed
abstract class UpdateSettlementStatusInput extends BaseInput with _$UpdateSettlementStatusInput {
  const UpdateSettlementStatusInput._();

  const factory UpdateSettlementStatusInput({
    required String roomId,
    required String settlementId,
    required SettlementStatus status,
  }) = _UpdateSettlementStatusInput;
}

@freezed
abstract class UpdateSettlementStatusOutput extends BaseOutput with _$UpdateSettlementStatusOutput {
  const UpdateSettlementStatusOutput._();

  const factory UpdateSettlementStatusOutput({
    required RoomExpenses expenses,
  }) = _UpdateSettlementStatusOutput;
}
