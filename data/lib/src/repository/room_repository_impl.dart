import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'source/api/mapper/letplay/api_account_room_data_mapper.dart';
import 'source/api/mapper/letplay/api_calendar_link_data_mapper.dart';
import 'source/api/mapper/letplay/api_expense_data_mapper.dart';
import 'source/api/mapper/letplay/api_my_expenses_data_mapper.dart';
import 'source/api/mapper/letplay/api_my_room_data_mapper.dart';
import 'source/api/mapper/letplay/api_room_collaboration_data_mapper.dart';
import 'source/api/mapper/letplay/api_room_data_mapper.dart';
import 'source/api/mapper/letplay/api_room_event_data_mapper.dart';
import 'source/api/mapper/letplay/api_room_expenses_data_mapper.dart';
import 'source/api/mapper/letplay/api_room_preview_data_mapper.dart';
import 'source/api/model/letplay/api_room_data.dart';
import 'source/api/room_api_service.dart';
import 'source/preference/app_preferences.dart';
import 'source/preference/room_token_store.dart';

@LazySingleton(as: RoomRepository)
class RoomRepositoryImpl implements RoomRepository {
  const RoomRepositoryImpl(
    this._service,
    this._preferences,
    this._tokens,
    this._roomDataMapper,
    this._accountRoomDataMapper,
    this._roomPreviewDataMapper,
    this._myRoomDataMapper,
    this._roomCollaborationDataMapper,
    this._roomExpensesDataMapper,
    this._myExpensesDataMapper,
    this._expenseDataMapper,
    this._calendarLinkDataMapper,
    this._eventMapper,
  );

  final RoomApiService _service;
  final AppPreferences _preferences;
  final RoomTokenStore _tokens;
  final ApiRoomDataMapper _roomDataMapper;
  final ApiAccountRoomDataMapper _accountRoomDataMapper;
  final ApiRoomPreviewDataMapper _roomPreviewDataMapper;
  final ApiMyRoomDataMapper _myRoomDataMapper;
  final ApiRoomCollaborationDataMapper _roomCollaborationDataMapper;
  final ApiRoomExpensesDataMapper _roomExpensesDataMapper;
  final ApiMyExpensesDataMapper _myExpensesDataMapper;
  final ApiExpenseDataMapper _expenseDataMapper;
  final ApiCalendarLinkDataMapper _calendarLinkDataMapper;
  final ApiRoomEventDataMapper _eventMapper;

  @override
  Future<Room> createRoom({
    required String requestId,
    required String guestId,
    required String displayName,
    required String roomName,
    String? eventDate,
    String? eventTime,
    String? region,
  }) async {
    final accountToken = await _optionalAccountToken();
    final data = await _service.createRoom(
      requestId: requestId,
      guestId: guestId,
      displayName: displayName,
      roomName: roomName,
      eventDate: eventDate,
      eventTime: eventTime,
      region: region,
      accessToken: accountToken,
    );
    await _saveIssuedToken(data, requireGuestToken: accountToken == null);
    return _mapRoom(data);
  }

  @override
  Future<List<AccountRoom>> getAccountRooms() async {
    final data = await _service.getAccountRooms(
      accessToken: await _accountToken(),
    );
    return _accountRoomDataMapper.mapToListEntity(data);
  }

  @override
  Future<RoomPreview> previewRoom({
    required String inviteCode,
  }) async {
    final data = await _service.previewRoom(
      inviteCode: inviteCode,
    );
    _requireId(data.id);
    return _roomPreviewDataMapper.mapToEntity(data);
  }

  @override
  Future<Room> joinRoom({
    required String guestId,
    required String displayName,
    required String inviteCode,
  }) async {
    final accountToken = await _optionalAccountToken();
    final data = await _service.joinRoom(
      guestId: guestId,
      displayName: displayName,
      inviteCode: inviteCode,
      accessToken: accountToken,
    );
    await _saveIssuedToken(data, requireGuestToken: accountToken == null);
    return _mapRoom(data);
  }

  @override
  Future<List<MyRoom>> getMyRooms() async {
    final accountToken = await _optionalAccountToken();
    final guestTokens = (await _tokens.readAll()).values.toSet().toList();
    if (accountToken == null && guestTokens.isEmpty) {
      return const [];
    }
    final data = await _service.getMyRooms(
      accessToken: accountToken,
      guestTokens: guestTokens,
    );
    return _myRoomDataMapper.mapToListEntity(data);
  }

  @override
  Future<Room> getRoom({
    required String roomId,
  }) async {
    final data = await _service.getRoom(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<void> claimRoom({
    required String roomId,
  }) async {
    final accountToken = await _accountToken();
    final guestToken = await _tokens.read(roomId);
    if (guestToken == null || guestToken.isEmpty) {
      throw const RemoteException(
        kind: RemoteExceptionKind.serverUndefined, httpErrorCode: 401,
      );
    }
    await _service.claimRoom(
      roomId: roomId, accessToken: accountToken, guestToken: guestToken,
    );
  }

  @override
  Future<void> leaveRoom({
    required String roomId,
  }) async {
    await _service.leaveRoom(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<void> removeRoomMember({
    required String roomId,
    required String membershipId,
  }) async {
    await _service.removeRoomMember(
      roomId: roomId,
      membershipId: membershipId,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<Room> endRoom({
    required String roomId,
  }) async {
    final data = await _service.endRoom(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> reopenRoom({
    required String roomId,
  }) async {
    final data = await _service.reopenRoom(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Stream<RoomEvent> watchRoomEvents({
    required String roomId,
    int? lastKnownRevision,
  }) async* {
    final token = await _roomToken(roomId);
    yield* _service.watchRoomEvents(
      roomId: roomId,
      accessToken: token,
      lastKnownRevision: lastKnownRevision,
    ).map(_eventMapper.mapToEntity);
  }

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
    final data = await _service.createProposal(
      roomId: roomId,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      location: location,
      estimatedCostPerPerson: estimatedCostPerPerson,
      latitude: latitude,
      longitude: longitude,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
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
    final data = await _service.updateProposal(
      roomId: roomId,
      proposalId: proposalId,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      location: location,
      estimatedCostPerPerson: estimatedCostPerPerson,
      latitude: latitude,
      longitude: longitude,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> deleteProposal({
    required String roomId,
    required String proposalId,
  }) async {
    final data = await _service.deleteProposal(
      roomId: roomId,
      proposalId: proposalId,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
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
    final data = await _service.setMyProposalVote(
      roomId: roomId,
      proposalId: proposalId,
      value: value,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> toggleProposalVote({
    required String roomId,
    required String proposalId,
  }) async {
    final data = await _service.toggleProposalVote(
      roomId: roomId,
      proposalId: proposalId,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> addProposalComment({
    required String roomId,
    required String proposalId,
    required String content,
  }) async {
    final data = await _service.addProposalComment(
      roomId: roomId,
      proposalId: proposalId,
      content: content,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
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
    final data = await _service.changeRoomPhase(
      roomId: roomId,
      phase: (phase == RoomPhase.ideas ? RoomPhase.collecting : phase).serverValue,
      selectedProposalId: selectedProposalId,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateItinerary({
    required String roomId,
    required List<String> selectedProposalIds,
  }) async {
    final data = await _service.updateItinerary(
      roomId: roomId,
      selectedProposalIds: selectedProposalIds,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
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
    final data = await _service.updateProposalCompletion(
      roomId: roomId,
      proposalId: proposalId,
      completed: completed,
      skipped: skipped,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateAvailabilityOptions({
    required String roomId,
    required List<String> startsAt,
    String? title,
  }) async {
    final data = await _service.updateAvailabilityOptions(
      roomId: roomId,
      startsAt: startsAt,
      title: title,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> addAvailabilitySlots({
    required String roomId,
    required List<String> startsAt,
  }) async {
    final data = await _service.addAvailabilitySlots(
      roomId: roomId,
      startsAt: startsAt,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateMyAvailability({
    required String roomId,
    required List<String> slotIds,
  }) async {
    final data = await _service.updateMyAvailability(
      roomId: roomId,
      slotIds: slotIds,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> addAvailabilityComment({
    required String roomId,
    required String slotId,
    required String content,
  }) async {
    final data = await _service.addAvailabilityComment(
      roomId: roomId,
      slotId: slotId,
      content: content,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> selectAvailabilitySlot({
    required String roomId,
    required String slotId,
  }) async {
    final data = await _service.selectAvailabilitySlot(
      roomId: roomId,
      slotId: slotId,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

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
  }) async {
    final data = await _service.updateRoomPlan(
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
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<Room> updateAttendance({
    required String roomId,
    required AttendanceStatus status,
  }) async {
    if (status == AttendanceStatus.unknown || status == AttendanceStatus.noResponse) {
      throw ArgumentError.value(status, 'status', 'Cannot submit response-only status');
    }
    final data = await _service.updateAttendance(
      roomId: roomId,
      status: status.serverValue,
      accessToken: await _roomToken(roomId),
    );
    return _mapRoom(data, expectedRoomId: roomId);
  }

  @override
  Future<void> updateMeetupPoint({
    required String roomId,
    required double latitude,
    required double longitude,
  }) async {
    await _service.updateMeetupPoint(
      roomId: roomId,
      latitude: latitude,
      longitude: longitude,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<void> updatePreferences({
    required String roomId,
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  }) async {
    await _service.updatePreferences(
      roomId: roomId,
      preferences: preferences,
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<void> updateRide({
    required String roomId,
    required bool hasVehicle,
    required int seatsAvailable,
    String? pickupArea,
    String? note,
  }) async {
    await _service.updateRide(
      roomId: roomId,
      hasVehicle: hasVehicle,
      seatsAvailable: seatsAvailable,
      pickupArea: pickupArea,
      note: note,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<RoomCollaboration> getRoomCollaboration({
    required String roomId,
  }) async {
    final data = await _service.getRoomCollaboration(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
    return _roomCollaborationDataMapper.mapToEntity(data);
  }

  @override
  Future<RoomExpenses> getRoomExpenses({
    required String roomId,
  }) async {
    final data = await _service.getRoomExpenses(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
    return _roomExpensesDataMapper.mapToEntity(data);
  }

  @override
  Future<MyExpenses> getMyExpenses({
    required String roomId,
  }) async {
    final data = await _service.getMyExpenses(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
    return _myExpensesDataMapper.mapToEntity(data);
  }

  @override
  Future<Expense> createExpense({
    required String roomId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) async {
    final data = await _service.createExpense(
      roomId: roomId,
      title: title,
      totalAmount: totalAmount,
      payers: payers.map(_allocation).toList(),
      shares: shares.map(_allocation).toList(),
      note: note,
      accessToken: await _roomToken(roomId),
    );
    _requireId(data.id);
    return _expenseDataMapper.mapToEntity(data);
  }

  @override
  Future<Expense> updateExpense({
    required String roomId,
    required String expenseId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) async {
    final data = await _service.updateExpense(
      roomId: roomId,
      expenseId: expenseId,
      title: title,
      totalAmount: totalAmount,
      payers: payers.map(_allocation).toList(),
      shares: shares.map(_allocation).toList(),
      note: note,
      accessToken: await _roomToken(roomId),
    );
    _requireId(data.id);
    return _expenseDataMapper.mapToEntity(data);
  }

  @override
  Future<void> deleteExpense({
    required String roomId,
    required String expenseId,
  }) async {
    await _service.deleteExpense(
      roomId: roomId,
      expenseId: expenseId,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<RoomExpenses> createSettlement({
    required String roomId,
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
  }) async {
    final data = await _service.createSettlement(
      roomId: roomId,
      fromMembershipId: fromMembershipId,
      toMembershipId: toMembershipId,
      amount: amount,
      accessToken: await _roomToken(roomId),
    );
    return _roomExpensesDataMapper.mapToEntity(data);
  }

  @override
  Future<RoomExpenses> updateSettlementStatus({
    required String roomId,
    required String settlementId,
    required SettlementStatus status,
  }) async {
    if (status == SettlementStatus.unknown) {
      throw ArgumentError.value(status, 'status', 'Cannot submit unknown status');
    }
    final data = await _service.updateSettlementStatus(
      roomId: roomId,
      settlementId: settlementId,
      status: status.serverValue,
      accessToken: await _roomToken(roomId),
    );
    return _roomExpensesDataMapper.mapToEntity(data);
  }

  @override
  Future<void> registerPushSubscription({
    required String roomId,
    required String endpoint,
    required String p256dh,
    required String auth,
  }) async {
    await _service.registerPushSubscription(
      roomId: roomId,
      endpoint: endpoint,
      p256dh: p256dh,
      auth: auth,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<void> markRoomNotificationsRead({
    required String roomId,
  }) async {
    await _service.markRoomNotificationsRead(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
  }

  @override
  Future<CalendarLink?> getCalendarLink({
    required String roomId,
  }) async {
    final data = await _service.getCalendarLink(
      roomId: roomId,
      accessToken: await _roomToken(roomId),
    );
    return data == null ? null : _calendarLinkDataMapper.mapToEntity(data);
  }

  @override
  Future<void> saveCalendarLink({
    required String roomId,
    required String eventId,
  }) async {
    await _service.saveCalendarLink(
      roomId: roomId,
      eventId: eventId,
      accessToken: await _roomToken(roomId),
    );
  }

  Future<String?> _optionalAccountToken() async {
    final token = await _preferences.accessToken;
    return token.isEmpty ? null : token;
  }

  Future<String> _accountToken() async {
    final token = await _optionalAccountToken();
    if (token == null) {
      throw const RemoteException(
        kind: RemoteExceptionKind.serverUndefined, httpErrorCode: 401,
      );
    }
    return token;
  }

  Future<String> _roomToken(String roomId) async {
    final guest = await _tokens.read(roomId);
    if (guest != null && guest.isNotEmpty) {
      return guest;
    }
    return _accountToken();
  }

  void _requireId(String? id) {
    if (id == null || id.trim().isEmpty) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
  }

  Future<void> _saveIssuedToken(
    ApiRoomData data, {
    required bool requireGuestToken,
  }) async {
    _requireId(data.id);
    final token = data.accessToken;
    if (token != null && token.isNotEmpty) {
      await _tokens.save(data.id!, token);
    } else if (requireGuestToken) {
      final savedToken = await _tokens.read(data.id!);
      if (savedToken == null || savedToken.isEmpty) {
        throw const RemoteException(kind: RemoteExceptionKind.decodeError);
      }
    }
  }

  Room _mapRoom(ApiRoomData data, {String? expectedRoomId}) {
    _requireId(data.id);
    if (expectedRoomId != null && data.id != expectedRoomId) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
    // BaseFutureUseCase logs outputs. Credentials must remain in secure storage.
    return _roomDataMapper.mapToEntity(data).copyWith(
      accessToken: Room.defaultAccessToken,
    );
  }

  Map<String, dynamic> _allocation(ExpenseAllocation value) => {
    'membershipId': value.membershipId,
    'amount': value.amount,
  };
}
