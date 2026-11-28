import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';
import 'api_member_balance_data_mapper.dart';
import 'api_settlement_data_mapper.dart';
import 'api_suggested_transfer_data_mapper.dart';

@Injectable()
class ApiExpenseBalancesDataMapper extends BaseDataMapper<ApiExpenseBalancesData, ExpenseBalances> {
  const ApiExpenseBalancesDataMapper(
    this._memberBalanceDataMapper,
    this._suggestedTransferDataMapper,
    this._settlementDataMapper,
  );

  final ApiMemberBalanceDataMapper _memberBalanceDataMapper;
  final ApiSuggestedTransferDataMapper _suggestedTransferDataMapper;
  final ApiSettlementDataMapper _settlementDataMapper;

  @override
  ExpenseBalances mapToEntity(ApiExpenseBalancesData? data) {
    return ExpenseBalances(
      members: data?.members == null
          ? ExpenseBalances.defaultMembers
          : _memberBalanceDataMapper.mapToListEntity(data!.members),
      suggestedTransfers: data?.suggestedTransfers == null
          ? ExpenseBalances.defaultSuggestedTransfers
          : _suggestedTransferDataMapper.mapToListEntity(data!.suggestedTransfers),
      settlements: data?.settlements == null
          ? ExpenseBalances.defaultSettlements
          : _settlementDataMapper.mapToListEntity(data!.settlements),
    );
  }
}
