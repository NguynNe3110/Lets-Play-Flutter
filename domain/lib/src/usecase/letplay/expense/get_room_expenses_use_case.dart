import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_room_expenses_use_case.freezed.dart';

@Injectable()
class GetRoomExpensesUseCase
    extends BaseFutureUseCase<GetRoomExpensesInput, GetRoomExpensesOutput> {
  const GetRoomExpensesUseCase(this._repository);

  final RoomExpenseRepository _repository;

  @protected
  @override
  Future<GetRoomExpensesOutput> buildUseCase(GetRoomExpensesInput input) async {
    final expenses = await _repository.getRoomExpenses(
      roomId: input.roomId,
    );

    return GetRoomExpensesOutput(expenses: expenses);
  }
}

@freezed
abstract class GetRoomExpensesInput extends BaseInput with _$GetRoomExpensesInput {
  const GetRoomExpensesInput._();

  const factory GetRoomExpensesInput({
    required String roomId,
  }) = _GetRoomExpensesInput;
}

@freezed
abstract class GetRoomExpensesOutput extends BaseOutput with _$GetRoomExpensesOutput {
  const GetRoomExpensesOutput._();

  const factory GetRoomExpensesOutput({
    required RoomExpenses expenses,
  }) = _GetRoomExpensesOutput;
}
