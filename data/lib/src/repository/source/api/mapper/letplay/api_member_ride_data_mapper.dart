import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_collaboration_data.dart';

@Injectable()
class ApiMemberRideDataMapper extends BaseDataMapper<ApiMemberRideData, MemberRide> {
  @override
  MemberRide mapToEntity(ApiMemberRideData? data) {
    return MemberRide(
      membershipId: data?.membershipId ?? MemberRide.defaultMembershipId,
      displayName: data?.displayName ?? MemberRide.defaultDisplayName,
      registered: data?.registered ?? MemberRide.defaultRegistered,
      hasVehicle: data?.hasVehicle ?? MemberRide.defaultHasVehicle,
      seatsAvailable: data?.seatsAvailable ?? MemberRide.defaultSeatsAvailable,
      pickupArea: data?.pickupArea ?? MemberRide.defaultPickupArea,
      note: data?.note ?? MemberRide.defaultNote,
    );
  }
}
