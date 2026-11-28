import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';
import 'api_expense_data_mapper.dart';
import 'api_member_balance_data_mapper.dart';
import 'api_settlement_data_mapper.dart';

@Injectable()
class ApiMyExpensesDataMapper extends BaseDataMapper<ApiMyExpensesData, MyExpenses> {
  const ApiMyExpensesDataMapper(
    this._expenseDataMapper,
    this._memberBalanceDataMapper,
    this._settlementDataMapper,
  );

  final ApiExpenseDataMapper _expenseDataMapper;
  final ApiMemberBalanceDataMapper _memberBalanceDataMapper;
  final ApiSettlementDataMapper _settlementDataMapper;

  @override
  MyExpenses mapToEntity(ApiMyExpensesData? data) {
    return MyExpenses(
      expenses: data?.expenses == null
          ? MyExpenses.defaultExpenses
          : _expenseDataMapper.mapToListEntity(data!.expenses),
      myBalance: data?.myBalance == null
          ? MyExpenses.defaultMyBalance
          : _memberBalanceDataMapper.mapToEntity(data!.myBalance),
      settlements: data?.settlements == null
          ? MyExpenses.defaultSettlements
          : _settlementDataMapper.mapToListEntity(data!.settlements),
    );
  }
}
