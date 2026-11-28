import '../../../domain.dart';

/// Room Proposal Repository.
abstract class RoomProposalRepository {
  /// POST /api/rooms/{roomId}/proposals
  Future<Room> createProposal({
    required String roomId,
    required String title,
    String? description,
    String? scheduledTime,
    String? location,
    int? estimatedCostPerPerson,
    double? latitude,
    double? longitude,
  });

  /// PUT /api/rooms/{roomId}/proposals/{proposalId}
  Future<Room> updateProposal({
    required String roomId,
    required String proposalId,
    required String title,
    String? description,
    String? scheduledTime,
    String? location,
    int? estimatedCostPerPerson,
    double? latitude,
    double? longitude,
  });

  /// DELETE /api/rooms/{roomId}/proposals/{proposalId}
  Future<Room> deleteProposal({
    required String roomId,
    required String proposalId,
  });

  /// PUT /api/rooms/{roomId}/proposals/{proposalId}/my-vote
  Future<Room> setMyProposalVote({
    required String roomId,
    required String proposalId,
    required int value,
  });

  /// POST /api/rooms/{roomId}/proposals/{proposalId}/vote
  Future<Room> toggleProposalVote({
    required String roomId,
    required String proposalId,
  });

  /// POST /api/rooms/{roomId}/proposals/{proposalId}/comments
  Future<Room> addProposalComment({
    required String roomId,
    required String proposalId,
    required String content,
  });

  /// POST /api/rooms/{roomId}/phase
  Future<Room> changeRoomPhase({
    required String roomId,
    required RoomPhase phase,
    String? selectedProposalId,
  });

  /// PUT /api/rooms/{roomId}/itinerary
  Future<Room> updateItinerary({
    required String roomId,
    required List<String> selectedProposalIds,
  });

  /// PUT /api/rooms/{roomId}/proposals/{proposalId}/completion
  Future<Room> updateProposalCompletion({
    required String roomId,
    required String proposalId,
    bool? completed,
    bool? skipped,
  });
}
