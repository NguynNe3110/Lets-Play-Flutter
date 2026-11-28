import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'update_expense_use_case.freezed.dart';

@Injectable()
class UpdateExpenseUseCase
    extends BaseFutureUseCase<UpdateExpenseInput, UpdateExpenseOutput> {
  const UpdateExpenseUseCase(this._repository);

  final RoomExpenseRepository _repository;

  @protected
  @override
  Future<UpdateExpenseOutput> buildUseCase(UpdateExpenseInput input) async {
    final expense = await _repository.updateExpense(
      roomId: input.roomId,
      expenseId: input.expenseId,
      title: input.title,
      totalAmount: input.totalAmount,
      payers: input.payers,
      shares: input.shares,
      note: input.note,
    );

    return UpdateExpenseOutput(expense: expense);
  }
}

@freezed
abstract class UpdateExpenseInput extends BaseInput with _$UpdateExpenseInput {
  const UpdateExpenseInput._();

  const factory UpdateExpenseInput({
    required String roomId,
    required String expenseId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) = _UpdateExpenseInput;
}

@freezed
abstract class UpdateExpenseOutput extends BaseOutput with _$UpdateExpenseOutput {
  const UpdateExpenseOutput._();

  const factory UpdateExpenseOutput({
    required Expense expense,
  }) = _UpdateExpenseOutput;
}
