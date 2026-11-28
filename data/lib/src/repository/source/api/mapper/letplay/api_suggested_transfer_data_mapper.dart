import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';

@Injectable()
class ApiSuggestedTransferDataMapper extends BaseDataMapper<ApiSuggestedTransferData, SuggestedTransfer> {
  @override
  SuggestedTransfer mapToEntity(ApiSuggestedTransferData? data) {
    return SuggestedTransfer(
      fromMembershipId: data?.fromMembershipId ?? SuggestedTransfer.defaultFromMembershipId,
      from: data?.from ?? SuggestedTransfer.defaultFrom,
      toMembershipId: data?.toMembershipId ?? SuggestedTransfer.defaultToMembershipId,
      to: data?.to ?? SuggestedTransfer.defaultTo,
      amount: data?.amount ?? SuggestedTransfer.defaultAmount,
    );
  }
}
