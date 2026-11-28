import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import 'room_repository_context.dart';

@LazySingleton(as: RoomProposalRepository)
class RoomProposalRepositoryImpl implements RoomProposalRepository {
  const RoomProposalRepositoryImpl(
    this._context,
  );

  final RoomRepositoryContext _context;

  @override
  Future<Room> createProposal({
    required String roomId,
    required String title,
    String? description,
    String? scheduledTime,
    String? location,
    int? estimatedCostPerPerson,
    double? latitude,
    double? longitude,
  }) async {
    final data = await _context.service.createProposal(
      roomId: roomId,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      location: location,
      estimatedCostPerPerson: estimatedCostPerPerson,
      latitude: latitude,
      longitude: longitude,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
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
  }) async {
    final data = await _context.service.updateProposal(
      roomId: roomId,
      proposalId: proposalId,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      location: location,
      estimatedCostPerPerson: estimatedCostPerPerson,
      latitude: latitude,
      longitude: longitude,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> deleteProposal({
    required String roomId,
    required String proposalId,
  }) async {
    final data = await _context.service.deleteProposal(
      roomId: roomId,
      proposalId: proposalId,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> setMyProposalVote({
    required String roomId,
    required String proposalId,
    required int value,
  }) async {
    if (value < 0 || value > 2) {
      throw RangeError.range(value, 0, 2, 'value');
    }
    final data = await _context.service.setMyProposalVote(
      roomId: roomId,
      proposalId: proposalId,
      value: value,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> toggleProposalVote({
    required String roomId,
    required String proposalId,
  }) async {
    final data = await _context.service.toggleProposalVote(
      roomId: roomId,
      proposalId: proposalId,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> addProposalComment({
    required String roomId,
    required String proposalId,
    required String content,
  }) async {
    final data = await _context.service.addProposalComment(
      roomId: roomId,
      proposalId: proposalId,
      content: content,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> changeRoomPhase({
    required String roomId,
    required RoomPhase phase,
    String? selectedProposalId,
  }) async {
    if (phase == RoomPhase.unknown) {
      throw ArgumentError.value(phase, 'phase', 'Cannot submit unknown phase');
    }
    final data = await _context.service.changeRoomPhase(
      roomId: roomId,
      phase: (phase == RoomPhase.ideas ? RoomPhase.collecting : phase).serverValue,
      selectedProposalId: selectedProposalId,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateItinerary({
    required String roomId,
    required List<String> selectedProposalIds,
  }) async {
    final data = await _context.service.updateItinerary(
      roomId: roomId,
      selectedProposalIds: selectedProposalIds,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateProposalCompletion({
    required String roomId,
    required String proposalId,
    bool? completed,
    bool? skipped,
  }) async {
    if (completed == null && skipped == null) {
      throw ArgumentError('Supply completed or skipped');
    }
    final data = await _context.service.updateProposalCompletion(
      roomId: roomId,
      proposalId: proposalId,
      completed: completed,
      skipped: skipped,
      accessToken: await _context.roomToken(roomId),
    );
    return _context.mapRoom(data, expectedRoomId: roomId);
  }

}
