import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';
import 'api_expense_allocation_data_mapper.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiExpenseDataMapper extends BaseDataMapper<ApiExpenseData, Expense> {
  const ApiExpenseDataMapper(
    this._expenseAllocationDataMapper,
  );

  final ApiExpenseAllocationDataMapper _expenseAllocationDataMapper;

  @override
  Expense mapToEntity(ApiExpenseData? data) {
    return Expense(
      id: data?.id ?? Expense.defaultId,
      title: data?.title ?? Expense.defaultTitle,
      totalAmount: data?.totalAmount ?? Expense.defaultTotalAmount,
      note: data?.note ?? Expense.defaultNote,
      createdAt: parseRoomInstant(data?.createdAt) ?? Expense.defaultCreatedAt,
      updatedAt: parseRoomInstant(data?.updatedAt) ?? Expense.defaultUpdatedAt,
      payers: data?.payers == null
          ? Expense.defaultPayers
          : _expenseAllocationDataMapper.mapToListEntity(data!.payers),
      shares: data?.shares == null
          ? Expense.defaultShares
          : _expenseAllocationDataMapper.mapToListEntity(data!.shares),
    );
  }
}
