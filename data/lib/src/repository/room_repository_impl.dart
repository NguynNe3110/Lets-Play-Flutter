import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

/// Compatibility facade. Business logic lives in repository/room/.
@LazySingleton(as: RoomRepository)
class RoomRepositoryImpl implements RoomRepository {
  const RoomRepositoryImpl(
    this._membership,
    this._proposal,
    this._availability,
    this._collaboration,
    this._expense,
    this._integration,
  );

  final RoomMembershipRepository _membership;
  final RoomProposalRepository _proposal;
  final RoomAvailabilityRepository _availability;
  final RoomCollaborationRepository _collaboration;
  final RoomExpenseRepository _expense;
  final RoomIntegrationRepository _integration;

  @override
  Future<Room> createRoom({
    required String requestId,
    required String guestId,
    required String displayName,
    required String roomName,
    String? eventDate,
    String? eventTime,
    String? region,
  }) =>
    _membership.createRoom(
      requestId: requestId,
      guestId: guestId,
      displayName: displayName,
      roomName: roomName,
      eventDate: eventDate,
      eventTime: eventTime,
      region: region,
    );

  @override
  Future<List<AccountRoom>> getAccountRooms() => _membership.getAccountRooms();

  @override
  Future<RoomPreview> previewRoom({required String inviteCode}) =>
    _membership.previewRoom(inviteCode: inviteCode);

  @override
  Future<Room> joinRoom({
    required String guestId,
    required String displayName,
    required String inviteCode,
  }) =>
    _membership.joinRoom(guestId: guestId, displayName: displayName, inviteCode: inviteCode);

  @override
  Future<List<MyRoom>> getMyRooms() => _membership.getMyRooms();

  @override
  Future<Room> getRoom({required String roomId}) => _membership.getRoom(roomId: roomId);

  @override
  Future<void> claimRoom({required String roomId}) => _membership.claimRoom(roomId: roomId);

  @override
  Future<void> leaveRoom({required String roomId}) => _membership.leaveRoom(roomId: roomId);

  @override
  Future<void> removeRoomMember({required String roomId, required String membershipId}) =>
    _membership.removeRoomMember(roomId: roomId, membershipId: membershipId);

  @override
  Future<Room> endRoom({required String roomId}) => _membership.endRoom(roomId: roomId);

  @override
  Future<Room> reopenRoom({required String roomId}) => _membership.reopenRoom(roomId: roomId);

  @override
  Stream<RoomEvent> watchRoomEvents({required String roomId, int? lastKnownRevision}) =>
    _membership.watchRoomEvents(roomId: roomId, lastKnownRevision: lastKnownRevision);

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
  }) =>
    _proposal.createProposal(
      roomId: roomId,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      location: location,
      estimatedCostPerPerson: estimatedCostPerPerson,
      latitude: latitude,
      longitude: longitude,
    );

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
  }) =>
    _proposal.updateProposal(
      roomId: roomId,
      proposalId: proposalId,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      location: location,
      estimatedCostPerPerson: estimatedCostPerPerson,
      latitude: latitude,
      longitude: longitude,
    );

  @override
  Future<Room> deleteProposal({required String roomId, required String proposalId}) =>
    _proposal.deleteProposal(roomId: roomId, proposalId: proposalId);

  @override
  Future<Room> setMyProposalVote({
    required String roomId,
    required String proposalId,
    required int value,
  }) =>
    _proposal.setMyProposalVote(roomId: roomId, proposalId: proposalId, value: value);

  @override
  Future<Room> toggleProposalVote({required String roomId, required String proposalId}) =>
    _proposal.toggleProposalVote(roomId: roomId, proposalId: proposalId);

  @override
  Future<Room> addProposalComment({
    required String roomId,
    required String proposalId,
    required String content,
  }) =>
    _proposal.addProposalComment(roomId: roomId, proposalId: proposalId, content: content);

  @override
  Future<Room> changeRoomPhase({
    required String roomId,
    required RoomPhase phase,
    String? selectedProposalId,
  }) =>
    _proposal.changeRoomPhase(roomId: roomId, phase: phase, selectedProposalId: selectedProposalId);

  @override
  Future<Room> updateItinerary({
    required String roomId,
    required List<String> selectedProposalIds,
  }) =>
    _proposal.updateItinerary(roomId: roomId, selectedProposalIds: selectedProposalIds);

  @override
  Future<Room> updateProposalCompletion({
    required String roomId,
    required String proposalId,
    bool? completed,
    bool? skipped,
  }) =>
    _proposal.updateProposalCompletion(
      roomId: roomId,
      proposalId: proposalId,
      completed: completed,
      skipped: skipped,
    );

  @override
  Future<Room> updateAvailabilityOptions({
    required String roomId,
    required List<String> startsAt,
    String? title,
  }) =>
    _availability.updateAvailabilityOptions(roomId: roomId, startsAt: startsAt, title: title);

  @override
  Future<Room> addAvailabilitySlots({required String roomId, required List<String> startsAt}) =>
    _availability.addAvailabilitySlots(roomId: roomId, startsAt: startsAt);

  @override
  Future<Room> updateMyAvailability({required String roomId, required List<String> slotIds}) =>
    _availability.updateMyAvailability(roomId: roomId, slotIds: slotIds);

  @override
  Future<Room> addAvailabilityComment({
    required String roomId,
    required String slotId,
    required String content,
  }) =>
    _availability.addAvailabilityComment(roomId: roomId, slotId: slotId, content: content);

  @override
  Future<Room> selectAvailabilitySlot({required String roomId, required String slotId}) =>
    _availability.selectAvailabilitySlot(roomId: roomId, slotId: slotId);

  @override
  Future<Room> updateRoomPlan({
    required String roomId,
    String? name,
    String? eventDate,
    String? eventTime,
    String? region,
    String? notes,
    double? latitude,
    double? longitude,
    String? weatherFallback,
    bool? cancelled,
  }) =>
    _collaboration.updateRoomPlan(
      roomId: roomId,
      name: name,
      eventDate: eventDate,
      eventTime: eventTime,
      region: region,
      notes: notes,
      latitude: latitude,
      longitude: longitude,
      weatherFallback: weatherFallback,
      cancelled: cancelled,
    );

  @override
  Future<Room> updateAttendance({required String roomId, required AttendanceStatus status}) =>
    _collaboration.updateAttendance(roomId: roomId, status: status);

  @override
  Future<void> updateMeetupPoint({
    required String roomId,
    required double latitude,
    required double longitude,
  }) =>
    _collaboration.updateMeetupPoint(roomId: roomId, latitude: latitude, longitude: longitude);

  @override
  Future<void> updatePreferences({
    required String roomId,
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  }) =>
    _collaboration.updatePreferences(
      roomId: roomId,
      preferences: preferences,
      budgetMin: budgetMin,
      budgetMax: budgetMax,
    );

  @override
  Future<void> updateRide({
    required String roomId,
    required bool hasVehicle,
    required int seatsAvailable,
    String? pickupArea,
    String? note,
  }) =>
    _collaboration.updateRide(
      roomId: roomId,
      hasVehicle: hasVehicle,
      seatsAvailable: seatsAvailable,
      pickupArea: pickupArea,
      note: note,
    );

  @override
  Future<RoomCollaboration> getRoomCollaboration({required String roomId}) =>
    _collaboration.getRoomCollaboration(roomId: roomId);

  @override
  Future<RoomExpenses> getRoomExpenses({required String roomId}) =>
    _expense.getRoomExpenses(roomId: roomId);

  @override
  Future<MyExpenses> getMyExpenses({required String roomId}) =>
    _expense.getMyExpenses(roomId: roomId);

  @override
  Future<Expense> createExpense({
    required String roomId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) =>
    _expense.createExpense(
      roomId: roomId,
      title: title,
      totalAmount: totalAmount,
      payers: payers,
      shares: shares,
      note: note,
    );

  @override
  Future<Expense> updateExpense({
    required String roomId,
    required String expenseId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) =>
    _expense.updateExpense(
      roomId: roomId,
      expenseId: expenseId,
      title: title,
      totalAmount: totalAmount,
      payers: payers,
      shares: shares,
      note: note,
    );

  @override
  Future<void> deleteExpense({required String roomId, required String expenseId}) =>
    _expense.deleteExpense(roomId: roomId, expenseId: expenseId);

  @override
  Future<RoomExpenses> createSettlement({
    required String roomId,
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
  }) =>
    _expense.createSettlement(
      roomId: roomId,
      fromMembershipId: fromMembershipId,
      toMembershipId: toMembershipId,
      amount: amount,
    );

  @override
  Future<RoomExpenses> updateSettlementStatus({
    required String roomId,
    required String settlementId,
    required SettlementStatus status,
  }) =>
    _expense.updateSettlementStatus(roomId: roomId, settlementId: settlementId, status: status);

  @override
  Future<void> registerPushSubscription({
    required String roomId,
    required String endpoint,
    required String p256dh,
    required String auth,
  }) =>
    _integration.registerPushSubscription(
      roomId: roomId,
      endpoint: endpoint,
      p256dh: p256dh,
      auth: auth,
    );

  @override
  Future<void> markRoomNotificationsRead({required String roomId}) =>
    _integration.markRoomNotificationsRead(roomId: roomId);

  @override
  Future<CalendarLink?> getCalendarLink({required String roomId}) =>
    _integration.getCalendarLink(roomId: roomId);

  @override
  Future<void> saveCalendarLink({required String roomId, required String eventId}) =>
    _integration.saveCalendarLink(roomId: roomId, eventId: eventId);

}
