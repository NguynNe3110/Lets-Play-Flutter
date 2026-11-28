import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';

@Injectable()
class ApiExpenseAllocationDataMapper extends BaseDataMapper<ApiExpenseAllocationData, ExpenseAllocation> {
  @override
  ExpenseAllocation mapToEntity(ApiExpenseAllocationData? data) {
    return ExpenseAllocation(
      membershipId: data?.membershipId ?? ExpenseAllocation.defaultMembershipId,
      displayName: data?.displayName ?? ExpenseAllocation.defaultDisplayName,
      amount: data?.amount ?? ExpenseAllocation.defaultAmount,
    );
  }
}
