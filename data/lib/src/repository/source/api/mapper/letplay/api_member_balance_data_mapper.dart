import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';

@Injectable()
class ApiMemberBalanceDataMapper extends BaseDataMapper<ApiMemberBalanceData, MemberBalance> {
  @override
  MemberBalance mapToEntity(ApiMemberBalanceData? data) {
    return MemberBalance(
      membershipId: data?.membershipId ?? MemberBalance.defaultMembershipId,
      displayName: data?.displayName ?? MemberBalance.defaultDisplayName,
      netAmount: data?.netAmount ?? MemberBalance.defaultNetAmount,
    );
  }
}
