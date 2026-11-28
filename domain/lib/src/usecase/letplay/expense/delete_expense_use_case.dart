import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'delete_expense_use_case.freezed.dart';

@Injectable()
class DeleteExpenseUseCase
    extends BaseFutureUseCase<DeleteExpenseInput, DeleteExpenseOutput> {
  const DeleteExpenseUseCase(this._repository);

  final RoomExpenseRepository _repository;

  @protected
  @override
  Future<DeleteExpenseOutput> buildUseCase(DeleteExpenseInput input) async {
    await _repository.deleteExpense(
      roomId: input.roomId,
      expenseId: input.expenseId,
    );

    return const DeleteExpenseOutput();
  }
}

@freezed
abstract class DeleteExpenseInput extends BaseInput with _$DeleteExpenseInput {
  const DeleteExpenseInput._();

  const factory DeleteExpenseInput({
    required String roomId,
    required String expenseId,
  }) = _DeleteExpenseInput;
}

@freezed
abstract class DeleteExpenseOutput extends BaseOutput with _$DeleteExpenseOutput {
  const DeleteExpenseOutput._();

  const factory DeleteExpenseOutput() = _DeleteExpenseOutput;
}
