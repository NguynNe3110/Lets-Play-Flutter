import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_proposal_data.dart';
import 'api_proposal_voter_data_mapper.dart';
import 'api_room_comment_data_mapper.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiProposalDataMapper extends BaseDataMapper<ApiProposalData, Proposal> {
  const ApiProposalDataMapper(
    this._proposalVoterDataMapper,
    this._roomCommentDataMapper,
  );

  final ApiProposalVoterDataMapper _proposalVoterDataMapper;
  final ApiRoomCommentDataMapper _roomCommentDataMapper;

  @override
  Proposal mapToEntity(ApiProposalData? data) {
    return Proposal(
      id: data?.id ?? Proposal.defaultId,
      createdByMe: data?.createdByMe ?? Proposal.defaultCreatedByMe,
      title: data?.title ?? Proposal.defaultTitle,
      description: data?.description ?? Proposal.defaultDescription,
      scheduledTime: data?.scheduledTime ?? Proposal.defaultScheduledTime,
      createdAt: parseRoomInstant(data?.createdAt) ?? Proposal.defaultCreatedAt,
      voteCount: data?.voteCount ?? Proposal.defaultVoteCount,
      voters: data?.voters == null
          ? Proposal.defaultVoters
          : _proposalVoterDataMapper.mapToListEntity(data!.voters),
      votedByMe: data?.votedByMe ?? Proposal.defaultVotedByMe,
      completed: data?.completed ?? Proposal.defaultCompleted,
      comments: data?.comments == null
          ? Proposal.defaultComments
          : _roomCommentDataMapper.mapToListEntity(data!.comments),
      location: data?.location ?? Proposal.defaultLocation,
      estimatedCostPerPerson: data?.estimatedCostPerPerson ?? Proposal.defaultEstimatedCostPerPerson,
      latitude: data?.latitude ?? Proposal.defaultLatitude,
      longitude: data?.longitude ?? Proposal.defaultLongitude,
      bordaScore: data?.bordaScore ?? Proposal.defaultBordaScore,
      myVoteValue: data?.myVoteValue ?? Proposal.defaultMyVoteValue,
      skipped: data?.skipped ?? Proposal.defaultSkipped,
    );
  }
}
