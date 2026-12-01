import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'room_detail_state.freezed.dart';

enum RoomDetailTab {
  plan('Lịch trình', KeoIconType.rooms),
  ideas('Đề xuất', KeoIconType.leaf),
  schedule('Hẹn & đi cùng', KeoIconType.clock),
  money('Chia tiền', KeoIconType.wallet),
  album('Album', KeoIconType.gallery),
  members('Thành viên', KeoIconType.users);

  const RoomDetailTab(this.label, this.icon);

  final String label;
  final KeoIconType icon;
}

enum RoomPlanSubTab {
  timeline('Lịch đang đi'),
  ideas('Đề xuất'),
  order('Sắp lịch');

  const RoomPlanSubTab(this.label);

  final String label;
}

@freezed
abstract class RoomDetailState extends BaseBlocState with _$RoomDetailState {
  const RoomDetailState._();

  const factory RoomDetailState({
    @Default('') String roomId,
    Room? room,
    RoomCollaboration? collaboration,
    RoomExpenses? expenses,
    RoomAlbum? album,
    @Default(<PhotoPlacement>[]) List<PhotoPlacement> albumPhotos,
    @Default(<PhotoComment>[]) List<PhotoComment> albumComments,
    @Default(<PhotoComment>[]) List<PhotoComment> activePhotoComments,
    @Default('') String activePhotoPlacementId,
    @Default(false) bool isLoadingPhotoComments,
    @Default(<Moment>[]) List<Moment> myMoments,
    CalendarLink? calendarLink,
    @Default(false) bool isLoggedIn,
    @Default(RoomDetailTab.plan) RoomDetailTab activeTab,
    @Default(RoomPlanSubTab.timeline) RoomPlanSubTab planSubTab,
    @Default(<String>[]) List<String> draftOrderIds,
    @Default(<String>[]) List<String> onlineMembershipIds,
    @Default('') String albumAuthorFilter,
    @Default('') String albumMonthFilter,
    @Default(true) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default('') String errorMessage,
    @Default('') String toastMessage,
    @Default(false) bool shouldPop,
  }) = _RoomDetailState;

  bool get isHost => room?.member?.role == RoomRole.host;
  bool get isOpen => room?.status == RoomStatus.open;
  String get myMembershipId => room?.member?.id ?? '';
}
