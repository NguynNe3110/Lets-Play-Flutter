import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';
import 'room_detail_state.dart';

part 'room_detail_event.freezed.dart';

abstract class RoomDetailEvent extends BaseBlocEvent {
  const RoomDetailEvent();
}

@freezed
abstract class RoomDetailInitiated extends RoomDetailEvent with _$RoomDetailInitiated {
  const RoomDetailInitiated._();

  const factory RoomDetailInitiated({
    required String roomId,
    String? initialTab,
  }) = _RoomDetailInitiated;
}

@freezed
abstract class RoomDetailRefreshed extends RoomDetailEvent with _$RoomDetailRefreshed {
  const RoomDetailRefreshed._();

  const factory RoomDetailRefreshed() = _RoomDetailRefreshed;
}

@freezed
abstract class RoomDetailTabChanged extends RoomDetailEvent with _$RoomDetailTabChanged {
  const RoomDetailTabChanged._();

  const factory RoomDetailTabChanged({
    required RoomDetailTab tab,
  }) = _RoomDetailTabChanged;
}

@freezed
abstract class RoomPlanSubTabChanged extends RoomDetailEvent with _$RoomPlanSubTabChanged {
  const RoomPlanSubTabChanged._();

  const factory RoomPlanSubTabChanged({
    required RoomPlanSubTab subTab,
  }) = _RoomPlanSubTabChanged;
}

@freezed
abstract class RoomProposalSaved extends RoomDetailEvent with _$RoomProposalSaved {
  const RoomProposalSaved._();

  const factory RoomProposalSaved({
    required String title,
    String? proposalId,
    String? description,
    String? location,
    int? estimatedCostPerPerson,
  }) = _RoomProposalSaved;
}

@freezed
abstract class RoomProposalDeleted extends RoomDetailEvent with _$RoomProposalDeleted {
  const RoomProposalDeleted._();

  const factory RoomProposalDeleted({
    required String proposalId,
  }) = _RoomProposalDeleted;
}

@freezed
abstract class RoomProposalVoted extends RoomDetailEvent with _$RoomProposalVoted {
  const RoomProposalVoted._();

  const factory RoomProposalVoted({
    required String proposalId,
    required int value,
  }) = _RoomProposalVoted;
}

@freezed
abstract class RoomProposalCommentAdded extends RoomDetailEvent with _$RoomProposalCommentAdded {
  const RoomProposalCommentAdded._();

  const factory RoomProposalCommentAdded({
    required String proposalId,
    required String content,
  }) = _RoomProposalCommentAdded;
}

@freezed
abstract class RoomProposalCompletionToggled extends RoomDetailEvent
    with _$RoomProposalCompletionToggled {
  const RoomProposalCompletionToggled._();

  const factory RoomProposalCompletionToggled({
    required String proposalId,
    required bool completed,
  }) = _RoomProposalCompletionToggled;
}

@freezed
abstract class RoomDraftOrderToggled extends RoomDetailEvent with _$RoomDraftOrderToggled {
  const RoomDraftOrderToggled._();

  const factory RoomDraftOrderToggled({
    required String proposalId,
  }) = _RoomDraftOrderToggled;
}

@freezed
abstract class RoomDraftOrderMoved extends RoomDetailEvent with _$RoomDraftOrderMoved {
  const RoomDraftOrderMoved._();

  const factory RoomDraftOrderMoved({
    required int index,
    required int delta,
  }) = _RoomDraftOrderMoved;
}

@freezed
abstract class RoomItineraryPublished extends RoomDetailEvent with _$RoomItineraryPublished {
  const RoomItineraryPublished._();

  const factory RoomItineraryPublished({
    String? eventTime,
    String? notes,
  }) = _RoomItineraryPublished;
}

@freezed
abstract class RoomNotesUpdated extends RoomDetailEvent with _$RoomNotesUpdated {
  const RoomNotesUpdated._();

  const factory RoomNotesUpdated({
    required String notes,
  }) = _RoomNotesUpdated;
}

@freezed
abstract class RoomAvailabilitySlotAdded extends RoomDetailEvent with _$RoomAvailabilitySlotAdded {
  const RoomAvailabilitySlotAdded._();

  const factory RoomAvailabilitySlotAdded({
    required String startsAt,
  }) = _RoomAvailabilitySlotAdded;
}

@freezed
abstract class RoomMyAvailabilityToggled extends RoomDetailEvent with _$RoomMyAvailabilityToggled {
  const RoomMyAvailabilityToggled._();

  const factory RoomMyAvailabilityToggled({
    required String slotId,
  }) = _RoomMyAvailabilityToggled;
}

@freezed
abstract class RoomAvailabilityCommentAdded extends RoomDetailEvent
    with _$RoomAvailabilityCommentAdded {
  const RoomAvailabilityCommentAdded._();

  const factory RoomAvailabilityCommentAdded({
    required String slotId,
    required String content,
  }) = _RoomAvailabilityCommentAdded;
}

@freezed
abstract class RoomAvailabilitySlotSelected extends RoomDetailEvent
    with _$RoomAvailabilitySlotSelected {
  const RoomAvailabilitySlotSelected._();

  const factory RoomAvailabilitySlotSelected({
    required String slotId,
  }) = _RoomAvailabilitySlotSelected;
}

@freezed
abstract class RoomAttendanceUpdated extends RoomDetailEvent with _$RoomAttendanceUpdated {
  const RoomAttendanceUpdated._();

  const factory RoomAttendanceUpdated({
    required AttendanceStatus status,
  }) = _RoomAttendanceUpdated;
}

@freezed
abstract class RoomRideUpdated extends RoomDetailEvent with _$RoomRideUpdated {
  const RoomRideUpdated._();

  const factory RoomRideUpdated({
    required bool hasVehicle,
    required int seatsAvailable,
    String? pickupArea,
    String? note,
  }) = _RoomRideUpdated;
}

@freezed
abstract class RoomPreferencesUpdated extends RoomDetailEvent with _$RoomPreferencesUpdated {
  const RoomPreferencesUpdated._();

  const factory RoomPreferencesUpdated({
    String? preferences,
    int? budgetMin,
    int? budgetMax,
  }) = _RoomPreferencesUpdated;
}

@freezed
abstract class RoomCalendarLinkSaved extends RoomDetailEvent with _$RoomCalendarLinkSaved {
  const RoomCalendarLinkSaved._();

  const factory RoomCalendarLinkSaved({
    required String eventId,
  }) = _RoomCalendarLinkSaved;
}

@freezed
abstract class RoomExpenseSaved extends RoomDetailEvent with _$RoomExpenseSaved {
  const RoomExpenseSaved._();

  const factory RoomExpenseSaved({
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? expenseId,
    String? note,
  }) = _RoomExpenseSaved;
}

@freezed
abstract class RoomExpenseDeleted extends RoomDetailEvent with _$RoomExpenseDeleted {
  const RoomExpenseDeleted._();

  const factory RoomExpenseDeleted({
    required String expenseId,
  }) = _RoomExpenseDeleted;
}

@freezed
abstract class RoomSettlementCreated extends RoomDetailEvent with _$RoomSettlementCreated {
  const RoomSettlementCreated._();

  const factory RoomSettlementCreated({
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
  }) = _RoomSettlementCreated;
}

@freezed
abstract class RoomSettlementStatusUpdated extends RoomDetailEvent
    with _$RoomSettlementStatusUpdated {
  const RoomSettlementStatusUpdated._();

  const factory RoomSettlementStatusUpdated({
    required String settlementId,
    required SettlementStatus status,
  }) = _RoomSettlementStatusUpdated;
}

@freezed
abstract class RoomAlbumPolicyUpdated extends RoomDetailEvent with _$RoomAlbumPolicyUpdated {
  const RoomAlbumPolicyUpdated._();

  const factory RoomAlbumPolicyUpdated({
    required AlbumPolicyMode mode,
    int? windowHours,
  }) = _RoomAlbumPolicyUpdated;
}

@freezed
abstract class RoomAlbumFiltersChanged extends RoomDetailEvent with _$RoomAlbumFiltersChanged {
  const RoomAlbumFiltersChanged._();

  const factory RoomAlbumFiltersChanged({
    String? authorId,
    String? month,
  }) = _RoomAlbumFiltersChanged;
}

@freezed
abstract class RoomPhotoReactionToggled extends RoomDetailEvent with _$RoomPhotoReactionToggled {
  const RoomPhotoReactionToggled._();

  const factory RoomPhotoReactionToggled({
    required String placementId,
    required PhotoReaction reaction,
    required bool isRemoving,
  }) = _RoomPhotoReactionToggled;
}

@freezed
abstract class RoomPhotoCommentsRequested extends RoomDetailEvent
    with _$RoomPhotoCommentsRequested {
  const RoomPhotoCommentsRequested._();

  const factory RoomPhotoCommentsRequested({
    required String placementId,
  }) = _RoomPhotoCommentsRequested;
}

@freezed
abstract class RoomPhotoCommentAdded extends RoomDetailEvent with _$RoomPhotoCommentAdded {
  const RoomPhotoCommentAdded._();

  const factory RoomPhotoCommentAdded({
    required String placementId,
    required String text,
  }) = _RoomPhotoCommentAdded;
}

@freezed
abstract class RoomPhotoCommentDeleted extends RoomDetailEvent with _$RoomPhotoCommentDeleted {
  const RoomPhotoCommentDeleted._();

  const factory RoomPhotoCommentDeleted({
    required String placementId,
    required String commentId,
  }) = _RoomPhotoCommentDeleted;
}

@freezed
abstract class RoomPlacementRemoved extends RoomDetailEvent with _$RoomPlacementRemoved {
  const RoomPlacementRemoved._();

  const factory RoomPlacementRemoved({
    required String placementId,
    String? reason,
  }) = _RoomPlacementRemoved;
}

@freezed
abstract class RoomAlbumCommentAdded extends RoomDetailEvent with _$RoomAlbumCommentAdded {
  const RoomAlbumCommentAdded._();

  const factory RoomAlbumCommentAdded({
    required String text,
  }) = _RoomAlbumCommentAdded;
}

@freezed
abstract class RoomAlbumCommentDeleted extends RoomDetailEvent with _$RoomAlbumCommentDeleted {
  const RoomAlbumCommentDeleted._();

  const factory RoomAlbumCommentDeleted({
    required String commentId,
  }) = _RoomAlbumCommentDeleted;
}

@freezed
abstract class RoomMomentLibraryRequested extends RoomDetailEvent
    with _$RoomMomentLibraryRequested {
  const RoomMomentLibraryRequested._();

  const factory RoomMomentLibraryRequested() = _RoomMomentLibraryRequested;
}

@freezed
abstract class RoomMomentAttached extends RoomDetailEvent with _$RoomMomentAttached {
  const RoomMomentAttached._();

  const factory RoomMomentAttached({
    required String momentId,
  }) = _RoomMomentAttached;
}

@freezed
abstract class RoomClaimed extends RoomDetailEvent with _$RoomClaimed {
  const RoomClaimed._();

  const factory RoomClaimed() = _RoomClaimed;
}

@freezed
abstract class RoomLeft extends RoomDetailEvent with _$RoomLeft {
  const RoomLeft._();

  const factory RoomLeft() = _RoomLeft;
}

@freezed
abstract class RoomMemberRemoved extends RoomDetailEvent with _$RoomMemberRemoved {
  const RoomMemberRemoved._();

  const factory RoomMemberRemoved({
    required String membershipId,
  }) = _RoomMemberRemoved;
}

@freezed
abstract class RoomEnded extends RoomDetailEvent with _$RoomEnded {
  const RoomEnded._();

  const factory RoomEnded() = _RoomEnded;
}

@freezed
abstract class RoomReopened extends RoomDetailEvent with _$RoomReopened {
  const RoomReopened._();

  const factory RoomReopened() = _RoomReopened;
}

@freezed
abstract class RoomSseEventReceived extends RoomDetailEvent with _$RoomSseEventReceived {
  const RoomSseEventReceived._();

  const factory RoomSseEventReceived({
    required RoomEvent event,
  }) = _RoomSseEventReceived;
}

@freezed
abstract class RoomDetailFeedbackCleared extends RoomDetailEvent with _$RoomDetailFeedbackCleared {
  const RoomDetailFeedbackCleared._();

  const factory RoomDetailFeedbackCleared() = _RoomDetailFeedbackCleared;
}
