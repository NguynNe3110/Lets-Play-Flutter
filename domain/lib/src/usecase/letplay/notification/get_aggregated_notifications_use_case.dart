import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain.dart';

part 'get_aggregated_notifications_use_case.freezed.dart';

@Injectable()
class GetAggregatedNotificationsUseCase extends BaseFutureUseCase<
    GetAggregatedNotificationsInput, GetAggregatedNotificationsOutput> {
  const GetAggregatedNotificationsUseCase(
    this._membershipRepository,
    this._collaborationRepository,
  );

  final RoomMembershipRepository _membershipRepository;
  final RoomCollaborationRepository _collaborationRepository;

  @protected
  @override
  Future<GetAggregatedNotificationsOutput> buildUseCase(
    GetAggregatedNotificationsInput input,
  ) async {
    final roomsMap = <String, String>{};

    try {
      final myRooms = await _membershipRepository.getMyRooms();
      for (final room in myRooms) {
        if (room.roomId.isNotEmpty) {
          roomsMap[room.roomId] = room.name;
        }
      }
    } catch (_) {
      // Fallback to account rooms when merged list fails.
    }

    if (roomsMap.isEmpty) {
      try {
        final accountRooms = await _membershipRepository.getAccountRooms();
        for (final room in accountRooms) {
          if (room.id.isNotEmpty) {
            roomsMap[room.id] = room.name;
          }
        }
      } catch (_) {
        // Ignore when unauthenticated; caller still gets empty list.
      }
    }

    final results = await Future.wait(
      roomsMap.entries.map((entry) async {
        try {
          final collab = await _collaborationRepository.getRoomCollaboration(
            roomId: entry.key,
          );
          return collab.notifications
              .map(
                (n) => AggregatedNotification(
                  id: n.id,
                  roomId: entry.key,
                  roomName: entry.value,
                  type: n.type,
                  title: n.title,
                  body: n.body,
                  createdAt: n.createdAt,
                  read: n.read,
                ),
              )
              .toList(growable: false);
        } catch (_) {
          // One room failing must not break notifications from other rooms.
          return const <AggregatedNotification>[];
        }
      }),
    );

    final merged = results.expand((items) => items).toList()
      ..sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        if (aTime == null && bTime == null) {
          return 0;
        }
        if (aTime == null) {
          return 1;
        }
        if (bTime == null) {
          return -1;
        }
        return bTime.compareTo(aTime);
      });

    return GetAggregatedNotificationsOutput(notifications: merged);
  }
}

@freezed
abstract class GetAggregatedNotificationsInput extends BaseInput
    with _$GetAggregatedNotificationsInput {
  const GetAggregatedNotificationsInput._();

  const factory GetAggregatedNotificationsInput() = _GetAggregatedNotificationsInput;
}

@freezed
abstract class GetAggregatedNotificationsOutput extends BaseOutput
    with _$GetAggregatedNotificationsOutput {
  const GetAggregatedNotificationsOutput._();

  const factory GetAggregatedNotificationsOutput({
    @Default(<AggregatedNotification>[]) List<AggregatedNotification> notifications,
  }) = _GetAggregatedNotificationsOutput;
}
