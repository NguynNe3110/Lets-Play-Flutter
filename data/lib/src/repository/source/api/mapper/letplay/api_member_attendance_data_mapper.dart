import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_collaboration_data.dart';

@Injectable()
class ApiMemberAttendanceDataMapper extends BaseDataMapper<ApiMemberAttendanceData, MemberAttendance> {
  @override
  MemberAttendance mapToEntity(ApiMemberAttendanceData? data) {
    return MemberAttendance(
      membershipId: data?.membershipId ?? MemberAttendance.defaultMembershipId,
      displayName: data?.displayName ?? MemberAttendance.defaultDisplayName,
      status: AttendanceStatus.values.firstWhere(
        (value) => value.serverValue == data?.status,
        orElse: () => MemberAttendance.defaultStatus,
      ),
    );
  }
}
