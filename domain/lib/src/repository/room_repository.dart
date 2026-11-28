import '../../domain.dart';

/// Room API contracts. Dates and local times use timezone-free ISO strings;
/// monetary values are integer VND. Authentication and token persistence are
/// managed by the data implementation.
abstract class RoomRepository {
  /// POST /api/rooms
  Future<Room> createRoom({
    required String requestId,
    required String guestId,
    required String displayName,
    required String roomName,
    String? eventDate,
    String? eventTime,
    String? region,
  });

  /// GET /api/auth/rooms
  Future<List<AccountRoom>> getAccountRooms();

  /// POST /api/rooms/preview
  Future<RoomPreview> previewRoom({
    required String inviteCode,
  });

  /// POST /api/rooms/join
  Future<Room> joinRoom({
    required String guestId,
    required String displayName,
    required String inviteCode,
  });

  /// GET /api/rooms/mine
  Future<List<MyRoom>> getMyRooms();

  /// GET /api/rooms/{roomId}
  Future<Room> getRoom({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/claim
  Future<void> claimRoom({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/leave
  Future<void> leaveRoom({
    required String roomId,
  });

  /// DELETE /api/rooms/{roomId}/members/{membershipId}
  Future<void> removeRoomMember({
    required String roomId,
    required String membershipId,
  });

  /// POST /api/rooms/{roomId}/end
  Future<Room> endRoom({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/reopen
  Future<Room> reopenRoom({
    required String roomId,
  });

  /// GET /api/rooms/{roomId}/events
  Stream<RoomEvent> watchRoomEvents({
    required String roomId,
    int? lastKnownRevision,
  });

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

  /// PUT /api/rooms/{roomId}/availability/options
  Future<Room> updateAvailabilityOptions({
    required String roomId,
    required List<String> startsAt,
    String? title,
  });

  /// POST /api/rooms/{roomId}/availability/slots
  Future<Room> addAvailabilitySlots({
    required String roomId,
    required List<String> startsAt,
  });

  /// PUT /api/rooms/{roomId}/availability
  Future<Room> updateMyAvailability({
    required String roomId,
    required List<String> slotIds,
  });

  /// POST /api/rooms/{roomId}/availability/{slotId}/comments
  Future<Room> addAvailabilityComment({
    required String roomId,
    required String slotId,
    required String content,
  });

  /// POST /api/rooms/{roomId}/availability/{slotId}/select
  Future<Room> selectAvailabilitySlot({
    required String roomId,
    required String slotId,
  });

  /// PUT /api/rooms/{roomId}/plan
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
  });

  /// PUT /api/rooms/{roomId}/attendance
  Future<Room> updateAttendance({
    required String roomId,
    required AttendanceStatus status,
  });

  /// PUT /api/rooms/{roomId}/meetup-point
  Future<void> updateMeetupPoint({
    required String roomId,
    required double latitude,
    required double longitude,
  });

  /// PUT /api/rooms/{roomId}/preferences
  Future<void> updatePreferences({
    required String roomId,
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  });

  /// PUT /api/rooms/{roomId}/ride
  Future<void> updateRide({
    required String roomId,
    required bool hasVehicle,
    required int seatsAvailable,
    String? pickupArea,
    String? note,
  });

  /// GET /api/rooms/{roomId}/collaboration
  Future<RoomCollaboration> getRoomCollaboration({
    required String roomId,
  });

  /// GET /api/rooms/{roomId}/expenses
  Future<RoomExpenses> getRoomExpenses({
    required String roomId,
  });

  /// GET /api/rooms/{roomId}/my-expenses
  Future<MyExpenses> getMyExpenses({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/expenses
  Future<Expense> createExpense({
    required String roomId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  });

  /// PUT /api/rooms/{roomId}/expenses/{expenseId}
  Future<Expense> updateExpense({
    required String roomId,
    required String expenseId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  });

  /// DELETE /api/rooms/{roomId}/expenses/{expenseId}
  Future<void> deleteExpense({
    required String roomId,
    required String expenseId,
  });

  /// POST /api/rooms/{roomId}/settlements
  Future<RoomExpenses> createSettlement({
    required String roomId,
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
  });

  /// PUT /api/rooms/{roomId}/settlements/{settlementId}
  Future<RoomExpenses> updateSettlementStatus({
    required String roomId,
    required String settlementId,
    required SettlementStatus status,
  });

  /// POST /api/rooms/{roomId}/push-subscriptions
  Future<void> registerPushSubscription({
    required String roomId,
    required String endpoint,
    required String p256dh,
    required String auth,
  });

  /// POST /api/rooms/{roomId}/notifications/read
  Future<void> markRoomNotificationsRead({
    required String roomId,
  });

  /// GET /api/rooms/{roomId}/calendar-link
  Future<CalendarLink?> getCalendarLink({
    required String roomId,
  });

  /// PUT /api/rooms/{roomId}/calendar-link
  Future<void> saveCalendarLink({
    required String roomId,
    required String eventId,
  });
}
