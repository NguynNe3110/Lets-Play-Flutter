import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'create_expense_use_case.freezed.dart';

@Injectable()
class CreateExpenseUseCase
    extends BaseFutureUseCase<CreateExpenseInput, CreateExpenseOutput> {
  const CreateExpenseUseCase(this._repository);

  final RoomExpenseRepository _repository;

  @protected
  @override
  Future<CreateExpenseOutput> buildUseCase(CreateExpenseInput input) async {
    final expense = await _repository.createExpense(
      roomId: input.roomId,
      title: input.title,
      totalAmount: input.totalAmount,
      payers: input.payers,
      shares: input.shares,
      note: input.note,
    );

    return CreateExpenseOutput(expense: expense);
  }
}

@freezed
abstract class CreateExpenseInput extends BaseInput with _$CreateExpenseInput {
  const CreateExpenseInput._();

  const factory CreateExpenseInput({
    required String roomId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) = _CreateExpenseInput;
}

@freezed
abstract class CreateExpenseOutput extends BaseOutput with _$CreateExpenseOutput {
  const CreateExpenseOutput._();

  const factory CreateExpenseOutput({
    required Expense expense,
  }) = _CreateExpenseOutput;
}
