import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'rooms_state.freezed.dart';

enum RoomsFilter {
  open('Hiện tại'),
  ended('Đã kết thúc'),
  cancelled('Đã hủy');

  const RoomsFilter(this.label);

  final String label;
}

@freezed
abstract class RoomsState extends BaseBlocState with _$RoomsState {
  const RoomsState._();

  const factory RoomsState({
    @Default(<AccountRoom>[]) List<AccountRoom> rooms,
    @Default(RoomsFilter.open) RoomsFilter filter,
    @Default(true) bool isLoading,
    @Default(false) bool isCreating,
    @Default('') String errorMessage,
    @Default('') String createErrorMessage,
    @Default('') String defaultDisplayName,
    String? createdRoomId,
  }) = _RoomsState;

  List<AccountRoom> get filteredRooms {
    return rooms.where((room) {
      switch (filter) {
        case RoomsFilter.open:
          return room.status == RoomStatus.open || room.status == RoomStatus.unknown;
        case RoomsFilter.ended:
          return room.status == RoomStatus.ended;
        case RoomsFilter.cancelled:
          return room.status == RoomStatus.cancelled;
      }
    }).toList(growable: false);
  }
}
