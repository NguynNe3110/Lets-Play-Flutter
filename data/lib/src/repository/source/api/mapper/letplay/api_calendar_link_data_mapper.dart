import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_calendar_link_data.dart';

@Injectable()
class ApiCalendarLinkDataMapper extends BaseDataMapper<ApiCalendarLinkData, CalendarLink> {
  @override
  CalendarLink mapToEntity(ApiCalendarLinkData? data) {
    return CalendarLink(
      eventId: data?.eventId ?? CalendarLink.defaultEventId,
    );
  }
}
