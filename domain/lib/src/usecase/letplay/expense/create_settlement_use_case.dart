import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'create_settlement_use_case.freezed.dart';

@Injectable()
class CreateSettlementUseCase
    extends BaseFutureUseCase<CreateSettlementInput, CreateSettlementOutput> {
  const CreateSettlementUseCase(this._repository);

  final RoomExpenseRepository _repository;

  @protected
  @override
  Future<CreateSettlementOutput> buildUseCase(CreateSettlementInput input) async {
    final expenses = await _repository.createSettlement(
      roomId: input.roomId,
      fromMembershipId: input.fromMembershipId,
      toMembershipId: input.toMembershipId,
      amount: input.amount,
    );

    return CreateSettlementOutput(expenses: expenses);
  }
}

@freezed
abstract class CreateSettlementInput extends BaseInput with _$CreateSettlementInput {
  const CreateSettlementInput._();

  const factory CreateSettlementInput({
    required String roomId,
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
  }) = _CreateSettlementInput;
}

@freezed
abstract class CreateSettlementOutput extends BaseOutput with _$CreateSettlementOutput {
  const CreateSettlementOutput._();

  const factory CreateSettlementOutput({
    required RoomExpenses expenses,
  }) = _CreateSettlementOutput;
}
