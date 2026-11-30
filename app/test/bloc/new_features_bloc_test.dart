// ignore_for_file: missing_run_bloc_catching
import 'package:app/app.dart';
import 'package:app/ui/notifications/bloc/notifications_bloc.dart';
import 'package:app/ui/notifications/bloc/notifications_event.dart';
import 'package:app/ui/notifications/bloc/notifications_state.dart';
import 'package:app/ui/room/bloc/rooms_bloc.dart';
import 'package:app/ui/room/bloc/rooms_event.dart';
import 'package:app/ui/room/bloc/rooms_state.dart';
import 'package:app/ui/settings/bloc/settings_bloc.dart';
import 'package:app/ui/settings/bloc/settings_event.dart';
import 'package:app/ui/settings/bloc/settings_state.dart';
import 'package:app/ui/timeline/bloc/timeline_bloc.dart';
import 'package:app/ui/timeline/bloc/timeline_event.dart';
import 'package:app/ui/timeline/bloc/timeline_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAppBloc extends Mock implements AppBloc {}

class _MockCommonBloc extends Mock implements CommonBloc {}

class _MockGetAccountRoomsUseCase extends Mock implements GetAccountRoomsUseCase {}

class _MockGetMyRoomsUseCase extends Mock implements GetMyRoomsUseCase {}

class _MockCreateRoomUseCase extends Mock implements CreateRoomUseCase {}

class _MockGetMyAccountUseCase extends Mock implements GetMyAccountUseCase {}

class _MockGetMyMomentsUseCase extends Mock implements GetMyMomentsUseCase {}

class _MockAddMomentPlacementsUseCase extends Mock implements AddMomentPlacementsUseCase {}

class _MockRemovePlacementUseCase extends Mock implements RemovePlacementUseCase {}

class _MockDeleteMomentUseCase extends Mock implements DeleteMomentUseCase {}

class _MockGetAggregatedNotificationsUseCase extends Mock
    implements GetAggregatedNotificationsUseCase {}

class _MockMarkRoomNotificationsReadUseCase extends Mock
    implements MarkRoomNotificationsReadUseCase {}

class _MockGetFriendsOverviewUseCase extends Mock implements GetFriendsOverviewUseCase {}

class _MockRespondFriendRequestUseCase extends Mock implements RespondFriendRequestUseCase {}

class _MockUpdateBlockStatusUseCase extends Mock implements UpdateBlockStatusUseCase {}

class _MockIsLoggedInUseCase extends Mock implements IsLoggedInUseCase {}

class _MockLogoutUseCase extends Mock implements LogoutUseCase {}

void _attachCommonDeps(
  BaseBloc bloc, {
  required AppNavigator navigator,
  required AppBloc appBloc,
  required CommonBloc commonBloc,
}) {
  bloc.navigator = navigator;
  bloc.appBloc = appBloc;
  bloc.commonBloc = commonBloc;
  bloc.exceptionMessageMapper = const ExceptionMessageMapper();
}

void main() {
  late _MockAppNavigator navigator;
  late _MockAppBloc appBloc;
  late _MockCommonBloc commonBloc;

  setUp(() {
    navigator = _MockAppNavigator();
    appBloc = _MockAppBloc();
    commonBloc = _MockCommonBloc();
  });

  group('RoomsBloc', () {
    late _MockGetAccountRoomsUseCase getAccountRooms;
    late _MockGetMyRoomsUseCase getMyRooms;
    late _MockCreateRoomUseCase createRoom;
    late _MockGetMyAccountUseCase getMyAccount;
    late RoomsBloc bloc;

    setUp(() {
      getAccountRooms = _MockGetAccountRoomsUseCase();
      getMyRooms = _MockGetMyRoomsUseCase();
      createRoom = _MockCreateRoomUseCase();
      getMyAccount = _MockGetMyAccountUseCase();
      bloc = RoomsBloc(getAccountRooms, getMyRooms, createRoom, getMyAccount);
      _attachCommonDeps(
        bloc,
        navigator: navigator,
        appBloc: appBloc,
        commonBloc: commonBloc,
      );
    });

    tearDown(() => bloc.close());

    blocTest<RoomsBloc, RoomsState>(
      'RoomsPageInitiated merges account and guest rooms',
      setUp: () {
        when(() => getAccountRooms.execute(const GetAccountRoomsInput())).thenAnswer(
          (_) async => const GetAccountRoomsOutput(
            rooms: [AccountRoom(id: 'r1', name: 'Đà Lạt', status: RoomStatus.open)],
          ),
        );
        when(() => getMyRooms.execute(const GetMyRoomsInput())).thenAnswer(
          (_) async => const GetMyRoomsOutput(
            rooms: [
              MyRoom(roomId: 'r1', name: 'Đà Lạt'),
              MyRoom(roomId: 'r2', name: 'Cafe tối'),
            ],
          ),
        );
        when(() => getMyAccount.execute(const GetMyAccountInput())).thenAnswer(
          (_) async => const GetMyAccountOutput(
            account: Account(id: 'u1', displayName: 'Minh'),
          ),
        );
      },
      build: () => bloc,
      act: (b) => b.add(const RoomsPageInitiated()),
      verify: (b) {
        expect(b.state.isLoading, isFalse);
        expect(b.state.rooms.length, 2);
        expect(b.state.defaultDisplayName, 'Minh');
      },
    );

    blocTest<RoomsBloc, RoomsState>(
      'RoomsFilterChanged updates active filter',
      build: () => bloc,
      act: (b) => b.add(const RoomsFilterChanged(filter: RoomsFilter.ended)),
      expect: () => [
        const RoomsState(filter: RoomsFilter.ended),
      ],
    );
  });

  group('TimelineBloc', () {
    late _MockGetMyMomentsUseCase getMyMoments;
    late _MockAddMomentPlacementsUseCase addPlacements;
    late _MockRemovePlacementUseCase removePlacement;
    late _MockDeleteMomentUseCase deleteMoment;
    late _MockGetAccountRoomsUseCase getAccountRooms;
    late _MockGetMyRoomsUseCase getMyRooms;
    late TimelineBloc bloc;

    setUp(() {
      getMyMoments = _MockGetMyMomentsUseCase();
      addPlacements = _MockAddMomentPlacementsUseCase();
      removePlacement = _MockRemovePlacementUseCase();
      deleteMoment = _MockDeleteMomentUseCase();
      getAccountRooms = _MockGetAccountRoomsUseCase();
      getMyRooms = _MockGetMyRoomsUseCase();
      bloc = TimelineBloc(
        getMyMoments,
        addPlacements,
        removePlacement,
        deleteMoment,
        getAccountRooms,
        getMyRooms,
      );
      _attachCommonDeps(
        bloc,
        navigator: navigator,
        appBloc: appBloc,
        commonBloc: commonBloc,
      );
    });

    tearDown(() => bloc.close());

    blocTest<TimelineBloc, TimelineState>(
      'TimelineInitiated loads moments and rooms, TimelineLayoutToggled switches view',
      setUp: () {
        when(() => getMyMoments.execute(const GetMyMomentsInput())).thenAnswer(
          (_) async => GetMyMomentsOutput(
            moments: [
              Moment(
                momentId: 'm1',
                publishedAt: DateTime(2026, 11, 20),
              ),
            ],
          ),
        );
        when(() => getAccountRooms.execute(const GetAccountRoomsInput())).thenAnswer(
          (_) async => const GetAccountRoomsOutput(
            rooms: [AccountRoom(id: 'r1', name: 'Đà Lạt')],
          ),
        );
        when(() => getMyRooms.execute(const GetMyRoomsInput())).thenAnswer(
          (_) async => const GetMyRoomsOutput(rooms: []),
        );
      },
      build: () => bloc,
      act: (b) async {
        b.add(const TimelineInitiated());
        await Future<void>.delayed(Duration.zero);
        b.add(const TimelineLayoutToggled());
      },
      verify: (b) {
        expect(b.state.isLoading, isFalse);
        expect(b.state.moments.length, 1);
        expect(b.state.availableRooms.length, 1);
        expect(b.state.isGridView, isTrue);
      },
    );
  });

  group('NotificationsBloc', () {
    late _MockGetAggregatedNotificationsUseCase getAggregated;
    late _MockMarkRoomNotificationsReadUseCase markRead;
    late _MockGetFriendsOverviewUseCase getFriends;
    late _MockRespondFriendRequestUseCase respondFriend;
    late NotificationsBloc bloc;

    setUp(() {
      getAggregated = _MockGetAggregatedNotificationsUseCase();
      markRead = _MockMarkRoomNotificationsReadUseCase();
      getFriends = _MockGetFriendsOverviewUseCase();
      respondFriend = _MockRespondFriendRequestUseCase();
      bloc = NotificationsBloc(getAggregated, markRead, getFriends, respondFriend);
      _attachCommonDeps(
        bloc,
        navigator: navigator,
        appBloc: appBloc,
        commonBloc: commonBloc,
      );
    });

    tearDown(() => bloc.close());

    blocTest<NotificationsBloc, NotificationsState>(
      'NotificationsInitiated loads notifications & incoming requests and filters unread',
      setUp: () {
        when(() => getAggregated.execute(const GetAggregatedNotificationsInput())).thenAnswer(
          (_) async => const GetAggregatedNotificationsOutput(
            notifications: [
              AggregatedNotification(id: 'n1', roomId: 'r1', title: 'Chưa đọc', read: false),
              AggregatedNotification(id: 'n2', roomId: 'r1', title: 'Đã đọc', read: true),
            ],
          ),
        );
        when(() => getFriends.execute(const GetFriendsOverviewInput())).thenAnswer(
          (_) async => const GetFriendsOverviewOutput(
            friendRequests: FriendRequests(
              incoming: [FriendRequest(id: 'req-1', senderDisplayName: 'Linh')],
            ),
          ),
        );
      },
      build: () => bloc,
      act: (b) async {
        b.add(const NotificationsInitiated());
        await Future<void>.delayed(Duration.zero);
        b.add(const NotificationsFilterChanged(filter: NotificationsFilter.unread));
      },
      verify: (b) {
        expect(b.state.isLoading, isFalse);
        expect(b.state.notifications.length, 2);
        expect(b.state.filteredNotifications.length, 1);
        expect(b.state.incomingRequests.length, 1);
      },
    );
  });

  group('SettingsBloc', () {
    late _MockGetMyAccountUseCase getMyAccount;
    late _MockGetFriendsOverviewUseCase getFriends;
    late _MockRespondFriendRequestUseCase respondFriend;
    late _MockUpdateBlockStatusUseCase updateBlock;
    late _MockIsLoggedInUseCase isLoggedIn;
    late _MockLogoutUseCase logout;
    late SettingsBloc bloc;

    setUp(() {
      getMyAccount = _MockGetMyAccountUseCase();
      getFriends = _MockGetFriendsOverviewUseCase();
      respondFriend = _MockRespondFriendRequestUseCase();
      updateBlock = _MockUpdateBlockStatusUseCase();
      isLoggedIn = _MockIsLoggedInUseCase();
      logout = _MockLogoutUseCase();
      bloc = SettingsBloc(
        getMyAccount,
        getFriends,
        respondFriend,
        updateBlock,
        isLoggedIn,
        logout,
      );
      _attachCommonDeps(
        bloc,
        navigator: navigator,
        appBloc: appBloc,
        commonBloc: commonBloc,
      );
    });

    tearDown(() => bloc.close());

    blocTest<SettingsBloc, SettingsState>(
      'SettingsInitiated loads account/friends and SettingsLogoutRequested invokes LogoutUseCase',
      setUp: () {
        when(() => isLoggedIn.execute(const IsLoggedInInput())).thenReturn(
          const IsLoggedInOutput(isLoggedIn: true),
        );
        when(() => getMyAccount.execute(const GetMyAccountInput())).thenAnswer(
          (_) async => const GetMyAccountOutput(
            account: Account(id: 'u1', displayName: 'Minh'),
          ),
        );
        when(() => getFriends.execute(const GetFriendsOverviewInput())).thenAnswer(
          (_) async => const GetFriendsOverviewOutput(
            friends: [Friend(accountId: 'f1', displayName: 'An')],
          ),
        );
        when(() => logout.execute(const LogoutInput())).thenAnswer(
          (_) async => const LogoutOutput(),
        );
      },
      build: () => bloc,
      act: (b) async {
        b.add(const SettingsInitiated());
        await Future<void>.delayed(Duration.zero);
        b.add(const SettingsLogoutRequested());
      },
      verify: (b) {
        expect(b.state.isLoading, isFalse);
        expect(b.state.isLoggedIn, isTrue);
        expect(b.state.friends.length, 1);
        verify(() => logout.execute(const LogoutInput())).called(1);
      },
    );
  });
}
