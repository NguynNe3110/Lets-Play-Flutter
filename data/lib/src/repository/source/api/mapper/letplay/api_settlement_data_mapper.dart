import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';

@Injectable()
class ApiSettlementDataMapper extends BaseDataMapper<ApiSettlementData, Settlement> {
  @override
  Settlement mapToEntity(ApiSettlementData? data) {
    return Settlement(
      id: data?.id ?? Settlement.defaultId,
      fromMembershipId: data?.fromMembershipId ?? Settlement.defaultFromMembershipId,
      from: data?.from ?? Settlement.defaultFrom,
      toMembershipId: data?.toMembershipId ?? Settlement.defaultToMembershipId,
      to: data?.to ?? Settlement.defaultTo,
      amount: data?.amount ?? Settlement.defaultAmount,
      status: SettlementStatus.values.firstWhere(
        (value) => value.serverValue == data?.status,
        orElse: () => Settlement.defaultStatus,
      ),
    );
  }
}
