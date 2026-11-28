import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_availability_slot_data.dart';
import 'api_room_comment_data_mapper.dart';

@Injectable()
class ApiAvailabilitySlotDataMapper extends BaseDataMapper<ApiAvailabilitySlotData, AvailabilitySlot> {
  const ApiAvailabilitySlotDataMapper(
    this._roomCommentDataMapper,
  );

  final ApiRoomCommentDataMapper _roomCommentDataMapper;

  @override
  AvailabilitySlot mapToEntity(ApiAvailabilitySlotData? data) {
    return AvailabilitySlot(
      id: data?.id ?? AvailabilitySlot.defaultId,
      startsAt: data?.startsAt ?? AvailabilitySlot.defaultStartsAt,
      availableCount: data?.availableCount ?? AvailabilitySlot.defaultAvailableCount,
      availableByMe: data?.availableByMe ?? AvailabilitySlot.defaultAvailableByMe,
      selected: data?.selected ?? AvailabilitySlot.defaultSelected,
      comments: data?.comments == null
          ? AvailabilitySlot.defaultComments
          : _roomCommentDataMapper.mapToListEntity(data!.comments),
    );
  }
}
