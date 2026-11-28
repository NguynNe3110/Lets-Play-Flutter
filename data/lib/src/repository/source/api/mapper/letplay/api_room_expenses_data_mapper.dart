import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';
import 'api_expense_audit_entry_data_mapper.dart';
import 'api_expense_balances_data_mapper.dart';
import 'api_expense_data_mapper.dart';

@Injectable()
class ApiRoomExpensesDataMapper extends BaseDataMapper<ApiRoomExpensesData, RoomExpenses> {
  const ApiRoomExpensesDataMapper(
    this._expenseDataMapper,
    this._expenseAuditEntryDataMapper,
    this._expenseBalancesDataMapper,
  );

  final ApiExpenseDataMapper _expenseDataMapper;
  final ApiExpenseAuditEntryDataMapper _expenseAuditEntryDataMapper;
  final ApiExpenseBalancesDataMapper _expenseBalancesDataMapper;

  @override
  RoomExpenses mapToEntity(ApiRoomExpensesData? data) {
    return RoomExpenses(
      expenses: data?.expenses == null
          ? RoomExpenses.defaultExpenses
          : _expenseDataMapper.mapToListEntity(data!.expenses),
      audit: data?.audit == null
          ? RoomExpenses.defaultAudit
          : _expenseAuditEntryDataMapper.mapToListEntity(data!.audit),
      balances: data?.balances == null
          ? RoomExpenses.defaultBalances
          : _expenseBalancesDataMapper.mapToEntity(data!.balances),
    );
  }
}
