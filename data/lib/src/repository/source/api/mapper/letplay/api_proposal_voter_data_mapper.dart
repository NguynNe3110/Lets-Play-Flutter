import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_proposal_data.dart';

@Injectable()
class ApiProposalVoterDataMapper extends BaseDataMapper<ApiProposalVoterData, ProposalVoter> {
  @override
  ProposalVoter mapToEntity(ApiProposalVoterData? data) {
    return ProposalVoter(
      displayName: data?.displayName ?? ProposalVoter.defaultDisplayName,
    );
  }
}
