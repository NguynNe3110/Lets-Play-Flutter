import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_proposal_data.freezed.dart';
part 'api_proposal_data.g.dart';

@freezed
abstract class ApiProposalData with _$ApiProposalData {
  const ApiProposalData._();

  const factory ApiProposalData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'createdByMe') bool? createdByMe,
    @JsonKey(name: 'title') String? title,
    @JsonKey(name: 'description') String? description,
    @JsonKey(name: 'scheduledTime') String? scheduledTime,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'voteCount') int? voteCount,
    @JsonKey(name: 'voters') List<ApiProposalVoterData>? voters,
    @JsonKey(name: 'votedByMe') bool? votedByMe,
    @JsonKey(name: 'completed') bool? completed,
    @JsonKey(name: 'comments') List<ApiRoomCommentData>? comments,
    @JsonKey(name: 'location') String? location,
    @JsonKey(name: 'estimatedCostPerPerson') int? estimatedCostPerPerson,
    @JsonKey(name: 'latitude') double? latitude,
    @JsonKey(name: 'longitude') double? longitude,
    @JsonKey(name: 'bordaScore') int? bordaScore,
    @JsonKey(name: 'myVoteValue') int? myVoteValue,
    @JsonKey(name: 'skipped') bool? skipped,
  }) = _ApiProposalData;

  factory ApiProposalData.fromJson(Map<String, dynamic> json) =>
      _$ApiProposalDataFromJson(json);
}

@freezed
abstract class ApiProposalVoterData with _$ApiProposalVoterData {
  const ApiProposalVoterData._();

  const factory ApiProposalVoterData({
    @JsonKey(name: 'displayName') String? displayName,
  }) = _ApiProposalVoterData;

  factory ApiProposalVoterData.fromJson(Map<String, dynamic> json) =>
      _$ApiProposalVoterDataFromJson(json);
}

@freezed
abstract class ApiRoomCommentData with _$ApiRoomCommentData {
  const ApiRoomCommentData._();

  const factory ApiRoomCommentData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'content') String? content,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'writtenByMe') bool? writtenByMe,
  }) = _ApiRoomCommentData;

  factory ApiRoomCommentData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomCommentDataFromJson(json);
}
