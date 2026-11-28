import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_collaboration_data.dart';

@Injectable()
class ApiMemberPreferenceDataMapper extends BaseDataMapper<ApiMemberPreferenceData, MemberPreference> {
  @override
  MemberPreference mapToEntity(ApiMemberPreferenceData? data) {
    return MemberPreference(
      membershipId: data?.membershipId ?? MemberPreference.defaultMembershipId,
      preferences: data?.preferences ?? MemberPreference.defaultPreferences,
      budgetMin: data?.budgetMin ?? MemberPreference.defaultBudgetMin,
      budgetMax: data?.budgetMax ?? MemberPreference.defaultBudgetMax,
    );
  }
}
