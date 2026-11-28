import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'client/room_api_client.dart';
import 'client/room_sse_client.dart';
import 'model/letplay/api_calendar_link_data.dart';
import 'model/letplay/api_room_collaboration_data.dart';
import 'model/letplay/api_room_data.dart';
import 'model/letplay/api_room_event_envelope.dart';
import 'model/letplay/api_room_expenses_data.dart';

/// Typed HTTP operations. The repository supplies credentials and converts DTOs.
@LazySingleton()
class RoomApiService {
  const RoomApiService(this._client, this._sseClient);

  final RoomApiClient _client;
  final RoomSseClient _sseClient;

  Future<ApiRoomData> createRoom({
    required String requestId,
    required String guestId,
    required String displayName,
    required String roomName,
    String? eventDate,
    String? eventTime,
    String? region,
    String? accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms',
      body: {
        'requestId': requestId,
        'guestId': guestId,
        'displayName': displayName,
        'roomName': roomName,
        'eventDate': eventDate,
        'eventTime': eventTime,
        'region': region,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<List<ApiAccountRoomData>> getAccountRooms({
    required String accessToken,
  }) {
    return _list<ApiAccountRoomData>(
      method: 'GET',
      path: '/api/auth/rooms',
      headers: _headers(accessToken),
      decoder: ApiAccountRoomData.fromJson,
    );
  }

  Future<ApiRoomPreviewData> previewRoom({
    required String inviteCode,
  }) {
    return _object<ApiRoomPreviewData>(
      method: 'POST',
      path: '/api/rooms/preview',
      body: {
        'inviteCode': inviteCode,
      },
      decoder: ApiRoomPreviewData.fromJson,
    );
  }

  Future<ApiRoomData> joinRoom({
    required String guestId,
    required String displayName,
    required String inviteCode,
    String? accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/join',
      body: {
        'guestId': guestId,
        'displayName': displayName,
        'inviteCode': inviteCode,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<List<ApiMyRoomData>> getMyRooms({
    String? accessToken,
    List<String> guestTokens = const [],
  }) {
    return _list<ApiMyRoomData>(
      method: 'GET',
      path: '/api/rooms/mine',
      headers: _headers(accessToken, {if (guestTokens.isNotEmpty) 'X-Guest-Tokens': guestTokens.join(',')}),
      decoder: ApiMyRoomData.fromJson,
    );
  }

  Future<ApiRoomData> getRoom({
    required String roomId,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'GET',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}',
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<void> claimRoom({
    required String roomId,
    required String accessToken,
    required String guestToken,
  }) {
    return _void(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/claim',
      headers: _headers(accessToken, {'X-Guest-Token': guestToken}),
    );
  }

  Future<void> leaveRoom({
    required String roomId,
    required String accessToken,
  }) {
    return _void(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/leave',
      headers: _headers(accessToken),
    );
  }

  Future<void> removeRoomMember({
    required String roomId,
    required String membershipId,
    required String accessToken,
  }) {
    return _void(
      method: 'DELETE',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/members/${Uri.encodeComponent(membershipId)}',
      headers: _headers(accessToken),
    );
  }

  Future<ApiRoomData> endRoom({
    required String roomId,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/end',
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> reopenRoom({
    required String roomId,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/reopen',
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> createProposal({
    required String roomId,
    required String title,
    required String accessToken,
    String? description,
    String? scheduledTime,
    String? location,
    int? estimatedCostPerPerson,
    double? latitude,
    double? longitude,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/proposals',
      body: {
        'title': title,
        'description': description,
        'scheduledTime': scheduledTime,
        'location': location,
        'estimatedCostPerPerson': estimatedCostPerPerson,
        'latitude': latitude,
        'longitude': longitude,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> updateProposal({
    required String roomId,
    required String proposalId,
    required String title,
    required String accessToken,
    String? description,
    String? scheduledTime,
    String? location,
    int? estimatedCostPerPerson,
    double? latitude,
    double? longitude,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/proposals/${Uri.encodeComponent(proposalId)}',
      body: {
        'title': title,
        'description': description,
        'scheduledTime': scheduledTime,
        'location': location,
        'estimatedCostPerPerson': estimatedCostPerPerson,
        'latitude': latitude,
        'longitude': longitude,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> deleteProposal({
    required String roomId,
    required String proposalId,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'DELETE',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/proposals/${Uri.encodeComponent(proposalId)}',
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> setMyProposalVote({
    required String roomId,
    required String proposalId,
    required int value,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/proposals/${Uri.encodeComponent(proposalId)}/my-vote',
      body: {
        'value': value,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> toggleProposalVote({
    required String roomId,
    required String proposalId,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/proposals/${Uri.encodeComponent(proposalId)}/vote',
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> addProposalComment({
    required String roomId,
    required String proposalId,
    required String content,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/proposals/${Uri.encodeComponent(proposalId)}/comments',
      body: {
        'content': content,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> changeRoomPhase({
    required String roomId,
    required String phase,
    required String accessToken,
    String? selectedProposalId,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/phase',
      body: {
        'phase': phase,
        if (selectedProposalId != null) 'selectedProposalId': selectedProposalId,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> updateItinerary({
    required String roomId,
    required List<String> selectedProposalIds,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/itinerary',
      body: {
        'selectedProposalIds': selectedProposalIds,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> updateProposalCompletion({
    required String roomId,
    required String proposalId,
    required String accessToken,
    bool? completed,
    bool? skipped,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/proposals/${Uri.encodeComponent(proposalId)}/completion',
      body: {
        if (completed != null) 'completed': completed,
        if (skipped != null) 'skipped': skipped,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> updateAvailabilityOptions({
    required String roomId,
    required List<String> startsAt,
    required String accessToken,
    String? title,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/availability/options',
      body: {
        'startsAt': startsAt,
        'title': title,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> addAvailabilitySlots({
    required String roomId,
    required List<String> startsAt,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/availability/slots',
      body: {
        'startsAt': startsAt,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> updateMyAvailability({
    required String roomId,
    required List<String> slotIds,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/availability',
      body: {
        'slotIds': slotIds,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> addAvailabilityComment({
    required String roomId,
    required String slotId,
    required String content,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/availability/${Uri.encodeComponent(slotId)}/comments',
      body: {
        'content': content,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> selectAvailabilitySlot({
    required String roomId,
    required String slotId,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/availability/${Uri.encodeComponent(slotId)}/select',
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> updateRoomPlan({
    required String roomId,
    required String accessToken,
    String? name,
    String? eventDate,
    String? eventTime,
    String? region,
    String? notes,
    double? latitude,
    double? longitude,
    String? weatherFallback,
    bool? cancelled,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/plan',
      body: {
        'name': name,
        'eventDate': eventDate,
        'eventTime': eventTime,
        'region': region,
        'notes': notes,
        'latitude': latitude,
        'longitude': longitude,
        'weatherFallback': weatherFallback,
        'cancelled': cancelled,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<ApiRoomData> updateAttendance({
    required String roomId,
    required String status,
    required String accessToken,
  }) {
    return _object<ApiRoomData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/attendance',
      body: {
        'status': status,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomData.fromJson,
    );
  }

  Future<void> updateMeetupPoint({
    required String roomId,
    required double latitude,
    required double longitude,
    required String accessToken,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/meetup-point',
      body: {
        'latitude': latitude,
        'longitude': longitude,
      },
      headers: _headers(accessToken),
    );
  }

  Future<void> updatePreferences({
    required String roomId,
    required String accessToken,
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/preferences',
      body: {
        'preferences': preferences,
        'budgetMin': budgetMin,
        'budgetMax': budgetMax,
      },
      headers: _headers(accessToken),
    );
  }

  Future<void> updateRide({
    required String roomId,
    required bool hasVehicle,
    required int seatsAvailable,
    required String accessToken,
    String? pickupArea,
    String? note,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/ride',
      body: {
        'hasVehicle': hasVehicle,
        'seatsAvailable': seatsAvailable,
        'pickupArea': pickupArea,
        'note': note,
      },
      headers: _headers(accessToken),
    );
  }

  Future<ApiRoomCollaborationData> getRoomCollaboration({
    required String roomId,
    required String accessToken,
  }) {
    return _object<ApiRoomCollaborationData>(
      method: 'GET',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/collaboration',
      headers: _headers(accessToken),
      decoder: ApiRoomCollaborationData.fromJson,
    );
  }

  Future<ApiRoomExpensesData> getRoomExpenses({
    required String roomId,
    required String accessToken,
  }) {
    return _object<ApiRoomExpensesData>(
      method: 'GET',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/expenses',
      headers: _headers(accessToken),
      decoder: ApiRoomExpensesData.fromJson,
    );
  }

  Future<ApiMyExpensesData> getMyExpenses({
    required String roomId,
    required String accessToken,
  }) {
    return _object<ApiMyExpensesData>(
      method: 'GET',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/my-expenses',
      headers: _headers(accessToken),
      decoder: ApiMyExpensesData.fromJson,
    );
  }

  Future<ApiExpenseData> createExpense({
    required String roomId,
    required String title,
    required int totalAmount,
    required List<Map<String, dynamic>> payers,
    required List<Map<String, dynamic>> shares,
    required String accessToken,
    String? note,
  }) {
    return _object<ApiExpenseData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/expenses',
      body: {
        'title': title,
        'totalAmount': totalAmount,
        'payers': payers,
        'shares': shares,
        'note': note,
      },
      headers: _headers(accessToken),
      decoder: ApiExpenseData.fromJson,
    );
  }

  Future<ApiExpenseData> updateExpense({
    required String roomId,
    required String expenseId,
    required String title,
    required int totalAmount,
    required List<Map<String, dynamic>> payers,
    required List<Map<String, dynamic>> shares,
    required String accessToken,
    String? note,
  }) {
    return _object<ApiExpenseData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/expenses/${Uri.encodeComponent(expenseId)}',
      body: {
        'title': title,
        'totalAmount': totalAmount,
        'payers': payers,
        'shares': shares,
        'note': note,
      },
      headers: _headers(accessToken),
      decoder: ApiExpenseData.fromJson,
    );
  }

  Future<void> deleteExpense({
    required String roomId,
    required String expenseId,
    required String accessToken,
  }) {
    return _void(
      method: 'DELETE',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/expenses/${Uri.encodeComponent(expenseId)}',
      headers: _headers(accessToken),
    );
  }

  Future<ApiRoomExpensesData> createSettlement({
    required String roomId,
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
    required String accessToken,
  }) {
    return _object<ApiRoomExpensesData>(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/settlements',
      body: {
        'fromMembershipId': fromMembershipId,
        'toMembershipId': toMembershipId,
        'amount': amount,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomExpensesData.fromJson,
    );
  }

  Future<ApiRoomExpensesData> updateSettlementStatus({
    required String roomId,
    required String settlementId,
    required String status,
    required String accessToken,
  }) {
    return _object<ApiRoomExpensesData>(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/settlements/${Uri.encodeComponent(settlementId)}',
      body: {
        'status': status,
      },
      headers: _headers(accessToken),
      decoder: ApiRoomExpensesData.fromJson,
    );
  }

  Future<void> registerPushSubscription({
    required String roomId,
    required String endpoint,
    required String p256dh,
    required String auth,
    required String accessToken,
  }) {
    return _void(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/push-subscriptions',
      body: {
        'endpoint': endpoint,
        'keys': {'p256dh': p256dh, 'auth': auth},
      },
      headers: _headers(accessToken),
    );
  }

  Future<void> markRoomNotificationsRead({
    required String roomId,
    required String accessToken,
  }) {
    return _void(
      method: 'POST',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/notifications/read',
      headers: _headers(accessToken),
    );
  }

  Future<ApiCalendarLinkData?> getCalendarLink({
    required String roomId,
    required String accessToken,
  }) {
    return _nullableCalendarLink(
      method: 'GET',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/calendar-link',
      headers: _headers(accessToken),
    );
  }

  Future<void> saveCalendarLink({
    required String roomId,
    required String eventId,
    required String accessToken,
  }) {
    return _void(
      method: 'PUT',
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/calendar-link',
      body: {
        'eventId': eventId,
      },
      headers: _headers(accessToken),
    );
  }

  Stream<ApiRoomEventEnvelope> watchRoomEvents({
    required String roomId,
    required String accessToken,
    int? lastKnownRevision,
  }) {
    return _sseClient.watch(
      path: '/api/rooms/${Uri.encodeComponent(roomId)}/events',
      accessToken: accessToken,
      lastKnownRevision: lastKnownRevision,
    ).where((event) => const {
      'ready', 'room.updated', 'room.presence', 'room.proposal-created',
    }.contains(event.type)).map((event) {
      try {
        return ApiRoomEventEnvelope(
          type: event.type,
          payload: _jsonObject(jsonDecode(event.data)),
        );
      } catch (_) {
        throw const RemoteException(kind: RemoteExceptionKind.decodeError);
      }
    });
  }

  Map<String, String> _headers(
    String? accessToken, [
    Map<String, String> extra = const {},
  ]) => {
    if (accessToken != null && accessToken.isNotEmpty)
      'Authorization': 'Bearer $accessToken',
    ...extra,
  };

  Map<String, dynamic> _jsonObject(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    return json;
  }

  Future<T> _object<T>({
    required String method,
    required String path,
    required T Function(Map<String, dynamic>) decoder,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final result = await _client.request<T>(
      method: method, path: path, body: body, headers: headers,
      decoder: (json) => decoder(_jsonObject(json)),
    );
    if (result == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
    return result;
  }

  Future<List<T>> _list<T>({
    required String method,
    required String path,
    required T Function(Map<String, dynamic>) decoder,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final result = await _client.request<List<T>>(
      method: method, path: path, body: body, headers: headers,
      decoder: (json) {
        if (json is! List<dynamic>) {
          throw const FormatException('Expected a JSON array');
        }
        return json.map((item) => decoder(_jsonObject(item))).toList();
      },
    );
    if (result == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
    return result;
  }

  Future<ApiCalendarLinkData?> _nullableCalendarLink({
    required String method,
    required String path,
    Map<String, String>? headers,
  }) => _client.request<ApiCalendarLinkData>(
    method: method, path: path, headers: headers,
    decoder: (json) => json == null || json == ''
        ? null : ApiCalendarLinkData.fromJson(_jsonObject(json)),
  );

  Future<void> _void({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    await _client.request<Object>(
      method: method, path: path, body: body, headers: headers,
    );
  }
}
