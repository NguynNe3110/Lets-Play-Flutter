import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_my_expenses_use_case.freezed.dart';

@Injectable()
class GetMyExpensesUseCase
    extends BaseFutureUseCase<GetMyExpensesInput, GetMyExpensesOutput> {
  const GetMyExpensesUseCase(this._repository);

  final RoomExpenseRepository _repository;

  @protected
  @override
  Future<GetMyExpensesOutput> buildUseCase(GetMyExpensesInput input) async {
    final expenses = await _repository.getMyExpenses(
      roomId: input.roomId,
    );

    return GetMyExpensesOutput(expenses: expenses);
  }
}

@freezed
abstract class GetMyExpensesInput extends BaseInput with _$GetMyExpensesInput {
  const GetMyExpensesInput._();

  const factory GetMyExpensesInput({
    required String roomId,
  }) = _GetMyExpensesInput;
}

@freezed
abstract class GetMyExpensesOutput extends BaseOutput with _$GetMyExpensesOutput {
  const GetMyExpensesOutput._();

  const factory GetMyExpensesOutput({
    required MyExpenses expenses,
  }) = _GetMyExpensesOutput;
}
