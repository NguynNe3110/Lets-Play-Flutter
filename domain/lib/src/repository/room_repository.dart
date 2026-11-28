import 'room/room_availability_repository.dart';
import 'room/room_collaboration_repository.dart';
import 'room/room_expense_repository.dart';
import 'room/room_integration_repository.dart';
import 'room/room_membership_repository.dart';
import 'room/room_proposal_repository.dart';

/// Compatibility contract combining the focused Room repositories.
abstract class RoomRepository implements
    RoomMembershipRepository,
    RoomProposalRepository,
    RoomAvailabilityRepository,
    RoomCollaborationRepository,
    RoomExpenseRepository,
    RoomIntegrationRepository {}
