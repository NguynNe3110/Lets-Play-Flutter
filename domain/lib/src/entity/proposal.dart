import 'package:freezed_annotation/freezed_annotation.dart';

part 'proposal.freezed.dart';

/// Activity proposal. `scheduledTime` is a timezone-free ISO local date-time.
/// `myVoteValue` is null when unvoted, otherwise 0, 1, or 2.
@freezed
abstract class Proposal with _$Proposal {
  const factory Proposal({
    @Default(Proposal.defaultId) String id,
    @Default(Proposal.defaultCreatedByMe) bool createdByMe,
    @Default(Proposal.defaultTitle) String title,
    @Default(Proposal.defaultDescription) String? description,
    @Default(Proposal.defaultScheduledTime) String? scheduledTime,
    @Default(Proposal.defaultCreatedAt) DateTime? createdAt,
    @Default(Proposal.defaultVoteCount) int voteCount,
    @Default(Proposal.defaultVoters) List<ProposalVoter> voters,
    @Default(Proposal.defaultVotedByMe) bool votedByMe,
    @Default(Proposal.defaultCompleted) bool completed,
    @Default(Proposal.defaultComments) List<RoomComment> comments,
    @Default(Proposal.defaultLocation) String? location,
    @Default(Proposal.defaultEstimatedCostPerPerson) int? estimatedCostPerPerson,
    @Default(Proposal.defaultLatitude) double? latitude,
    @Default(Proposal.defaultLongitude) double? longitude,
    @Default(Proposal.defaultBordaScore) int bordaScore,
    @Default(Proposal.defaultMyVoteValue) int? myVoteValue,
    @Default(Proposal.defaultSkipped) bool skipped,
  }) = _Proposal;

  static const defaultId = '';
  static const defaultCreatedByMe = false;
  static const defaultTitle = '';
  static const String? defaultDescription = null;
  static const String? defaultScheduledTime = null;
  static const DateTime? defaultCreatedAt = null;
  static const defaultVoteCount = 0;
  static const defaultVoters = <ProposalVoter>[];
  static const defaultVotedByMe = false;
  static const defaultCompleted = false;
  static const defaultComments = <RoomComment>[];
  static const String? defaultLocation = null;
  static const int? defaultEstimatedCostPerPerson = null;
  static const double? defaultLatitude = null;
  static const double? defaultLongitude = null;
  static const defaultBordaScore = 0;
  static const int? defaultMyVoteValue = null;
  static const defaultSkipped = false;
}

@freezed
abstract class ProposalVoter with _$ProposalVoter {
  const factory ProposalVoter({
    @Default(ProposalVoter.defaultDisplayName) String displayName,
  }) = _ProposalVoter;

  static const defaultDisplayName = '';
}

@freezed
abstract class RoomComment with _$RoomComment {
  const factory RoomComment({
    @Default(RoomComment.defaultId) String id,
    @Default(RoomComment.defaultDisplayName) String displayName,
    @Default(RoomComment.defaultContent) String content,
    @Default(RoomComment.defaultCreatedAt) DateTime? createdAt,
    @Default(RoomComment.defaultWrittenByMe) bool writtenByMe,
  }) = _RoomComment;

  static const defaultId = '';
  static const defaultDisplayName = '';
  static const defaultContent = '';
  static const DateTime? defaultCreatedAt = null;
  static const defaultWrittenByMe = false;
}
