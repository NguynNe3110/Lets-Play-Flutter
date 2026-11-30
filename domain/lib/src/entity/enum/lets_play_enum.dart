/// Room planning phases, including the legacy IDEAS value.
enum RoomPhase {
  collecting('COLLECTING'),
  ideas('IDEAS'),
  voting('VOTING'),
  finalized('FINALIZED'),
  unknown('UNKNOWN');

  const RoomPhase(this.serverValue);
  final String serverValue;
}

enum RoomStatus {
  open('OPEN'),
  cancelled('CANCELLED'),
  ended('ENDED'),
  unknown('UNKNOWN');

  const RoomStatus(this.serverValue);
  final String serverValue;
}

enum RoomRole {
  host('HOST'),
  member('MEMBER'),
  unknown('UNKNOWN');

  const RoomRole(this.serverValue);
  final String serverValue;
}

enum AttendanceStatus {
  noResponse('NO_RESPONSE'),
  going('GOING'),
  maybe('MAYBE'),
  notGoing('NOT_GOING'),
  onTheWay('ON_THE_WAY'),
  late('LATE'),
  arrived('ARRIVED'),
  unknown('UNKNOWN');

  const AttendanceStatus(this.serverValue);
  final String serverValue;
}

enum SettlementStatus {
  paid('PAID'),
  pending('PENDING'),
  unknown('UNKNOWN');

  const SettlementStatus(this.serverValue);
  final String serverValue;
}

enum PlacementKind {
  room('ROOM'),
  personal('PERSONAL'),
  unknown('UNKNOWN');

  const PlacementKind(this.serverValue);
  final String serverValue;
}

enum PhotoReaction {
  heart('HEART'),
  laugh('LAUGH'),
  wow('WOW'),
  fire('FIRE'),
  sad('SAD'),
  unknown('UNKNOWN');

  const PhotoReaction(this.serverValue);
  final String serverValue;
}

enum AlbumPolicyMode {
  open('OPEN'),
  windowed('WINDOWED'),
  viewOnly('VIEW_ONLY'),
  unknown('UNKNOWN');

  const AlbumPolicyMode(this.serverValue);
  final String serverValue;
}

enum AlbumWriteState {
  open('OPEN'),
  readOnly('READ_ONLY'),
  unknown('UNKNOWN');

  const AlbumWriteState(this.serverValue);
  final String serverValue;
}

enum MessageState {
  sent('SENT'),
  recalled('RECALLED'),
  unknown('UNKNOWN');

  const MessageState(this.serverValue);
  final String serverValue;
}

enum PersonalAudienceMode {
  owner('OWNER'),
  allFriendsSnapshot('ALL_FRIENDS_SNAPSHOT'),
  selectedFriends('SELECTED_FRIENDS'),
  unknown('UNKNOWN');

  const PersonalAudienceMode(this.serverValue);
  final String serverValue;
}
