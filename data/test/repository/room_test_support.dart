import 'package:data/data.dart';
import 'package:data/src/repository/room/room_repository_context.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';

class MockRoomHttpAdapter extends Mock implements HttpClientAdapter {}
class MockRoomPreferences extends Mock implements AppPreferences {}
class MockRoomTokenStore extends Mock implements RoomTokenStore {}

class RoomTestMappers {
  RoomTestMappers() {
    final proposalVoterMapper = ApiProposalVoterDataMapper();
    final roomCommentMapper = ApiRoomCommentDataMapper();
    final proposalMapper = ApiProposalDataMapper(proposalVoterMapper, roomCommentMapper);
    final availabilitySlotMapper = ApiAvailabilitySlotDataMapper(roomCommentMapper);
    final roomMemberMapper = ApiRoomMemberDataMapper();
    final roomMapper = ApiRoomDataMapper(roomMemberMapper, proposalMapper, availabilitySlotMapper);
    final roomPreviewMapper = ApiRoomPreviewDataMapper();
    final accountRoomMapper = ApiAccountRoomDataMapper();
    final myRoomMapper = ApiMyRoomDataMapper();
    final memberAttendanceMapper = ApiMemberAttendanceDataMapper();
    final memberPreferenceMapper = ApiMemberPreferenceDataMapper();
    final memberRideMapper = ApiMemberRideDataMapper();
    final roomNotificationMapper = ApiRoomNotificationDataMapper();
    final planHistoryEntryMapper = ApiPlanHistoryEntryDataMapper();
    final roomCollaborationMapper = ApiRoomCollaborationDataMapper(memberAttendanceMapper, memberPreferenceMapper, memberRideMapper, roomNotificationMapper, planHistoryEntryMapper);
    final expenseAllocationMapper = ApiExpenseAllocationDataMapper();
    final expenseMapper = ApiExpenseDataMapper(expenseAllocationMapper);
    final expenseAuditEntryMapper = ApiExpenseAuditEntryDataMapper();
    final memberBalanceMapper = ApiMemberBalanceDataMapper();
    final suggestedTransferMapper = ApiSuggestedTransferDataMapper();
    final settlementMapper = ApiSettlementDataMapper();
    final expenseBalancesMapper = ApiExpenseBalancesDataMapper(memberBalanceMapper, suggestedTransferMapper, settlementMapper);
    final roomExpensesMapper = ApiRoomExpensesDataMapper(expenseMapper, expenseAuditEntryMapper, expenseBalancesMapper);
    final myExpensesMapper = ApiMyExpensesDataMapper(expenseMapper, memberBalanceMapper, settlementMapper);
    final calendarLinkMapper = ApiCalendarLinkDataMapper();
    final roomReadyEventMapper = ApiRoomReadyEventDataMapper();
    final roomUpdatedEventMapper = ApiRoomUpdatedEventDataMapper();
    final roomPresenceEventMapper = ApiRoomPresenceEventDataMapper();
    final roomProposalCreatedEventMapper = ApiRoomProposalCreatedEventDataMapper();
    room = roomMapper;
    accountRoom = accountRoomMapper;
    roomPreview = roomPreviewMapper;
    myRoom = myRoomMapper;
    roomCollaboration = roomCollaborationMapper;
    roomExpenses = roomExpensesMapper;
    myExpenses = myExpensesMapper;
    expense = expenseMapper;
    calendarLink = calendarLinkMapper;
    events = ApiRoomEventDataMapper(
      roomReadyEventMapper, roomUpdatedEventMapper,
      roomPresenceEventMapper, roomProposalCreatedEventMapper,
    );
  }

  late final ApiRoomDataMapper room;
  late final ApiAccountRoomDataMapper accountRoom;
  late final ApiRoomPreviewDataMapper roomPreview;
  late final ApiMyRoomDataMapper myRoom;
  late final ApiRoomCollaborationDataMapper roomCollaboration;
  late final ApiRoomExpensesDataMapper roomExpenses;
  late final ApiMyExpensesDataMapper myExpenses;
  late final ApiExpenseDataMapper expense;
  late final ApiCalendarLinkDataMapper calendarLink;
  late final ApiRoomEventDataMapper events;

  RoomRepositoryImpl repository(
    RoomApiService service,
    AppPreferences preferences,
    RoomTokenStore tokens,
  ) {
    final context = RoomRepositoryContext(service, preferences, tokens, room);
    return RoomRepositoryImpl(
      RoomMembershipRepositoryImpl(context, accountRoom, roomPreview, myRoom, events),
      RoomProposalRepositoryImpl(context),
      RoomAvailabilityRepositoryImpl(context),
      RoomCollaborationRepositoryImpl(context, roomCollaboration),
      RoomExpenseRepositoryImpl(context, roomExpenses, myExpenses, expense),
      RoomIntegrationRepositoryImpl(context, calendarLink),
    );
  }
}
